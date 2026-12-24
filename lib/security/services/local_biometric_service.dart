import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricOutcome {
  success,
  failed,
  cancelled,
  notEnrolled,
  unavailable,
  lockedOut,
  error,
}

class BiometricAuthResult {
  final BiometricOutcome outcome;
  final String? errorKey;
  final String? details;

  const BiometricAuthResult({
    required this.outcome,
    this.errorKey,
    this.details,
  });

  bool get isSuccess => outcome == BiometricOutcome.success;
}

abstract class BiometricAuthService {
  Future<bool> isBiometricAvailable();
  Future<bool> isDeviceCredentialAvailable();
  Future<List<BiometricType>> getEnrolledBiometrics();
  Future<BiometricAuthResult> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  });
  Future<BiometricAuthResult> authenticateWithDeviceCredential({
    required String localizedReason,
  });
}

class LocalBiometricAuthService implements BiometricAuthService {
  final LocalAuthentication _auth;

  LocalBiometricAuthService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final enrolled = await _auth.getAvailableBiometrics();
      return supported && canCheck && enrolled.isNotEmpty;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isDeviceCredentialAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on MissingPluginException {
      return const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<BiometricAuthResult> authenticate({
    required String localizedReason,
    bool biometricOnly = true,
  }) async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final enrolled = await _auth.getAvailableBiometrics();

      if (!supported || (biometricOnly && !canCheck)) {
        return const BiometricAuthResult(
          outcome: BiometricOutcome.unavailable,
          errorKey: 'biometric_unavailable',
        );
      }
      if (biometricOnly && enrolled.isEmpty) {
        return const BiometricAuthResult(
          outcome: BiometricOutcome.notEnrolled,
          errorKey: 'biometric_not_enrolled',
        );
      }

      final ok = await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: true,
        sensitiveTransaction: true,
      );

      if (ok) {
        return const BiometricAuthResult(outcome: BiometricOutcome.success);
      }
      return const BiometricAuthResult(
        outcome: BiometricOutcome.failed,
        errorKey: 'biometric_failed',
      );
    } on LocalAuthException catch (e) {
      return _mapLocalAuthException(e);
    } on MissingPluginException {
      return const BiometricAuthResult(
        outcome: BiometricOutcome.unavailable,
        errorKey: 'biometric_unavailable',
      );
    } catch (e) {
      return BiometricAuthResult(
        outcome: BiometricOutcome.error,
        errorKey: 'biometric_error',
        details: e.toString(),
      );
    }
  }

  @override
  Future<BiometricAuthResult> authenticateWithDeviceCredential({
    required String localizedReason,
  }) async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        return const BiometricAuthResult(
          outcome: BiometricOutcome.unavailable,
          errorKey: 'biometric_unavailable',
        );
      }
      final ok = await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
        sensitiveTransaction: true,
      );
      if (ok) {
        return const BiometricAuthResult(outcome: BiometricOutcome.success);
      }
      return const BiometricAuthResult(
        outcome: BiometricOutcome.failed,
        errorKey: 'biometric_failed',
      );
    } on LocalAuthException catch (e) {
      return _mapLocalAuthException(e);
    } on MissingPluginException {
      return const BiometricAuthResult(
        outcome: BiometricOutcome.unavailable,
        errorKey: 'biometric_unavailable',
      );
    } catch (e) {
      return BiometricAuthResult(
        outcome: BiometricOutcome.error,
        errorKey: 'biometric_error',
        details: e.toString(),
      );
    }
  }

  BiometricAuthResult _mapLocalAuthException(LocalAuthException e) {
    switch (e.code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.timeout:
      case LocalAuthExceptionCode.userRequestedFallback:
        return BiometricAuthResult(
          outcome: BiometricOutcome.cancelled,
          errorKey: 'biometric_cancelled',
          details: e.description,
        );
      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return BiometricAuthResult(
          outcome: BiometricOutcome.notEnrolled,
          errorKey: 'biometric_not_enrolled',
          details: e.description,
        );
      case LocalAuthExceptionCode.noBiometricHardware:
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
      case LocalAuthExceptionCode.noCredentialsSet:
        return BiometricAuthResult(
          outcome: BiometricOutcome.unavailable,
          errorKey: 'biometric_unavailable',
          details: e.description,
        );
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return BiometricAuthResult(
          outcome: BiometricOutcome.lockedOut,
          errorKey: 'biometric_locked_out',
          details: e.description,
        );
      case LocalAuthExceptionCode.uiUnavailable:
      case LocalAuthExceptionCode.authInProgress:
      case LocalAuthExceptionCode.deviceError:
      case LocalAuthExceptionCode.unknownError:
        return BiometricAuthResult(
          outcome: BiometricOutcome.error,
          errorKey: 'biometric_error',
          details: e.description,
        );
    }
  }
}
