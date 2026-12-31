import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'snapshot.dart';
import 'snapshot_json.dart';

const _format = 'budget-backup';
const _version = 1;
const _kdfName = 'argon2id';
const _saltLength = 16;
const _nonceLength = 12;
const _macLength = 16;

enum BackupError {
  notABackup,
  unsupportedVersion,

  /// Authenticated encryption cannot tell one from the other.
  wrongPasswordOrDamaged,
}

final class BackupException implements Exception {
  const BackupException(this.error);
  final BackupError error;

  @override
  String toString() => 'Backup rejected: ${error.name}';
}

/// A budget with the files of its [photos], by media id.
final class BackupContent {
  const BackupContent(this.budget, [this.photos = const {}]);

  final BudgetSnapshot budget;
  final Map<String, Uint8List> photos;
}

/// Only keeps the photos the app still shows and has the file of. Videos are
/// too heavy for a backup.
Map<String, Object?> contentToJson(BackupContent content) {
  final kept = [
    for (final m in content.budget.shownMedia)
      if (m.kind == MediaKind.photo && content.photos.containsKey(m.id)) m,
  ];
  return {
    ...snapshotToJson(content.budget.withMedia(kept)),
    'photos': {for (final m in kept) m.id: base64Encode(content.photos[m.id]!)},
  };
}

/// Throws [FormatException].
BackupContent contentFromJson(Map<String, Object?> json) {
  final budget = snapshotFromJson(json);
  final Map<String, Uint8List> photos;
  try {
    // Older backups have none.
    final files = json['photos'] as Map<String, Object?>? ?? const {};
    photos = {
      for (final m in budget.media)
        if (files[m.id] case final data?) m.id: base64Decode(data as String),
    };
  } on TypeError {
    throw const FormatException('Invalid photos');
  }
  final kept = [
    for (final m in budget.media)
      if (photos.containsKey(m.id)) m,
  ];
  return BackupContent(budget.withMedia(kept), photos);
}

/// Encrypts [content] into a file only [password] can open. Runs in an
/// isolate.
Future<Uint8List> encodeBackup(BackupContent content, String password) async {
  if (password.isEmpty) throw ArgumentError('The password is empty');
  return Isolate.run(() => _encode(content, password));
}

/// Reads and checks a whole backup. Throws [BackupException].
Future<BackupContent> decodeBackup(Uint8List bytes, String password) =>
    Isolate.run(() => _decode(bytes, password));

final class _Kdf {
  const _Kdf(this.memory, this.iterations, this.parallelism, this.salt);

  final int memory;
  final int iterations;
  final int parallelism;
  final List<int> salt;

  /// A crafted file could otherwise freeze the phone.
  bool get isReasonable =>
      memory >= 8192 &&
      memory <= 65536 &&
      iterations >= 1 &&
      iterations <= 10 &&
      parallelism >= 1 &&
      parallelism <= 4 &&
      salt.length == _saltLength;

  /// Authenticated with the data, so that none of it can be changed.
  List<int> get header => utf8.encode(
    '$_format|$_version|$_kdfName|$memory|$iterations|$parallelism|'
    '${base64Encode(salt)}',
  );

  Future<SecretKey> deriveKey(String password) => Argon2id(
    memory: memory,
    iterations: iterations,
    parallelism: parallelism,
    hashLength: 32,
  ).deriveKeyFromPassword(password: password, nonce: salt);
}

final _cipher = AesGcm.with256bits();

Future<Uint8List> _encode(BackupContent content, String password) async {
  final random = Random.secure();
  final kdf = _Kdf(19456, 2, 1, [
    for (var i = 0; i < _saltLength; i++) random.nextInt(256),
  ]);
  final box = await _cipher.encrypt(
    gzip.encode(utf8.encode(jsonEncode(contentToJson(content)))),
    secretKey: await kdf.deriveKey(password),
    aad: kdf.header,
  );
  return utf8.encode(
    jsonEncode({
      'format': _format,
      'version': _version,
      'kdf': {
        'name': _kdfName,
        'memory': kdf.memory,
        'iterations': kdf.iterations,
        'parallelism': kdf.parallelism,
        'salt': base64Encode(kdf.salt),
      },
      'nonce': base64Encode(box.nonce),
      'mac': base64Encode(box.mac.bytes),
      'data': base64Encode(box.cipherText),
    }),
  );
}

Future<BackupContent> _decode(Uint8List bytes, String password) async {
  final (kdf, box) = _readFile(bytes);
  final List<int> content;
  try {
    content = await _cipher.decrypt(
      box,
      secretKey: await kdf.deriveKey(password),
      aad: kdf.header,
    );
  } on SecretBoxAuthenticationError {
    throw const BackupException(BackupError.wrongPasswordOrDamaged);
  }
  try {
    return contentFromJson(
      jsonDecode(utf8.decode(gzip.decode(content))) as Map<String, Object?>,
    );
  } on Exception {
    throw const BackupException(BackupError.notABackup);
  }
}

(_Kdf, SecretBox) _readFile(Uint8List bytes) {
  try {
    final json = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    if (json['format'] != _format) throw const FormatException();
    if (json['version'] as int != _version) {
      throw const BackupException(BackupError.unsupportedVersion);
    }
    final kdfJson = json['kdf'] as Map<String, Object?>;
    final kdf = _Kdf(
      kdfJson['memory'] as int,
      kdfJson['iterations'] as int,
      kdfJson['parallelism'] as int,
      base64Decode(kdfJson['salt'] as String),
    );
    final nonce = base64Decode(json['nonce'] as String);
    final mac = base64Decode(json['mac'] as String);
    if (kdfJson['name'] != _kdfName ||
        !kdf.isReasonable ||
        nonce.length != _nonceLength ||
        mac.length != _macLength) {
      throw const FormatException();
    }
    final data = base64Decode(json['data'] as String);
    return (kdf, SecretBox(data, nonce: nonce, mac: Mac(mac)));
  } on BackupException {
    rethrow;
  } catch (_) {
    // Bad JSON, base64 or types: it is simply not one of our files.
    throw const BackupException(BackupError.notABackup);
  }
}
