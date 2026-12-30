import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

enum AuthResult {
  success,
  refused,

  /// The phone has no lock at all.
  noPhoneLock,

  /// The phone did not answer. It may work again later.
  unavailable,
}

/// The lock of the phone: fingerprint, face, code or pattern.
abstract interface class Authenticator {
  Future<bool> hasPhoneLock();
  Future<AuthResult> authenticate();
}

final authenticatorProvider = Provider<Authenticator>(
  (_) => PhoneAuthenticator(),
);

final class PhoneAuthenticator implements Authenticator {
  final _auth = LocalAuthentication();

  @override
  Future<bool> hasPhoneLock() => _auth.isDeviceSupported();

  @override
  Future<AuthResult> authenticate() async {
    try {
      if (!await hasPhoneLock()) return AuthResult.noPhoneLock;
      final isDone = await _auth.authenticate(
        localizedReason: 'Pour voir ton budget',
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'Déverrouille Milego',
            signInHint: '',
            cancelButton: 'Annuler',
          ),
        ],
        sensitiveTransaction: false,
        persistAcrossBackgrounding: true,
      );
      return isDone ? AuthResult.success : AuthResult.refused;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet => AuthResult.noPhoneLock,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback => AuthResult.refused,
        _ => AuthResult.unavailable,
      };
    } on Exception {
      return AuthResult.unavailable;
    }
  }
}
