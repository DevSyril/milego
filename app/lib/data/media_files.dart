import 'dart:io';
import 'dart:typed_data';

import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'providers.dart';

/// Enough for a full screen, light enough for a backup.
const _photoSide = 1600.0;
const _photoQuality = 80;

/// The photos and videos of the projects, named after their id. Their content
/// never changes.
abstract interface class MediaFiles {
  /// Takes over a [picked] file, and deletes it.
  Future<void> keep(String id, File picked);
  Future<void> write(String id, Uint8List bytes);

  /// Null when the file is gone.
  Future<Uint8List?> read(String id);
  File file(String id);
  ImageProvider image(String id);

  /// Deletes all the others.
  Future<void> sweep(Set<String> kept);
}

final class FileMediaFiles implements MediaFiles {
  FileMediaFiles(this._dir);

  FileMediaFiles.nextTo(File database)
    : this(Directory(p.join(database.parent.path, 'media')));

  final Directory _dir;

  @override
  File file(String id) => File(p.join(_dir.path, id));

  @override
  Future<void> keep(String id, File picked) async {
    await _dir.create(recursive: true);
    await picked.copy(file(id).path);
    await picked.delete();
  }

  @override
  Future<void> write(String id, Uint8List bytes) async {
    await _dir.create(recursive: true);
    // Beside it first: a full phone must not damage a photo already there.
    final part = File('${file(id).path}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(file(id).path);
  }

  @override
  Future<Uint8List?> read(String id) async {
    try {
      return await file(id).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  ImageProvider image(String id) => FileImage(file(id));

  @override
  Future<void> sweep(Set<String> kept) async {
    if (!await _dir.exists()) return;
    await for (final f in _dir.list()) {
      if (f is File && !kept.contains(p.basename(f.path))) await f.delete();
    }
  }
}

/// Deletes the files that nothing in [s] shows any more. Only done when the
/// app starts, so that every "Annuler" still finds them.
Future<void> sweepMedia(File database, BudgetSnapshot s) async {
  // A budget set aside may open again: its photos are still its own.
  await for (final f in database.parent.list()) {
    if (p.basename(f.path).contains('.unreadable.db')) return;
  }
  await FileMediaFiles.nextTo(database)
      .sweep({for (final m in s.shownMedia) m.id});
}

final class PickedMedia {
  const PickedMedia(this.file, this.kind);

  final File file;
  final MediaKind kind;
}

abstract interface class MediaPicker {
  /// Empty when the user gives up.
  Future<List<PickedMedia>> pick({required int limit});

  /// Deletes every copy that choosing left behind.
  Future<void> clean();
}

/// Android's own picker: the app only sees what the user chose.
final class GalleryPicker implements MediaPicker {
  @override
  Future<List<PickedMedia>> pick({required int limit}) async {
    final picked = await ImagePicker().pickMultipleMedia(
      maxWidth: _photoSide,
      maxHeight: _photoSide,
      imageQuality: _photoQuality,
      limit: limit,
      // The place and the date of a photo are not needed.
      requestFullMetadata: false,
    );
    return [
      // Older phones ignore the limit.
      for (final f in picked.take(limit))
        PickedMedia(File(f.path), mediaKindOf(f.path, f.mimeType)),
    ];
  }

  @override
  Future<void> clean() async =>
      deletePickedCopies(await getTemporaryDirectory());
}

/// Android rarely says the type, and names videos in many ways: what is not
/// known as a photo is one.
MediaKind mediaKindOf(String path, [String? mimeType]) {
  final isPhoto =
      mimeType?.startsWith('image/') ??
      const {
        '.jpg',
        '.jpeg',
        '.png',
        '.webp',
        '.gif',
        '.heic',
        '.heif',
        '.avif',
        '.bmp',
      }.contains(p.extension(path).toLowerCase());
  return isPhoto ? MediaKind.photo : MediaKind.video;
}

final _uuid = RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$');

/// The picker copies each original to a folder of [cache] named by a UUID,
/// then a reduced photo beside, and leaves them there.
Future<void> deletePickedCopies(Directory cache) async {
  if (!await cache.exists()) return;
  await for (final f in cache.list()) {
    final name = p.basename(f.path);
    if (f is Directory && _uuid.hasMatch(name)) {
      await f.delete(recursive: true);
    } else if (f is File && name.startsWith('scaled_')) {
      await f.delete();
    }
  }
}

/// Only read below [launchProvider], once the budget is open.
final mediaFilesProvider = Provider<MediaFiles>(
  (ref) => FileMediaFiles.nextTo(ref.watch(databaseFileProvider).requireValue),
);
final mediaPickerProvider = Provider<MediaPicker>((_) => GalleryPicker());
