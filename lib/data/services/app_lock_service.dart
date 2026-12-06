import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

abstract class BiometricAuthenticator {
  Future<bool> isDeviceSupported();
  Future<bool> authenticate({required String localizedReason});
}

class DeviceBiometricAuthenticator implements BiometricAuthenticator {
  DeviceBiometricAuthenticator([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isDeviceSupported() => _auth.isDeviceSupported();

  @override
  Future<bool> authenticate({required String localizedReason}) =>
      _auth.authenticate(localizedReason: localizedReason);
}

final biometricAuthenticatorProvider = Provider<BiometricAuthenticator>((ref) {
  return DeviceBiometricAuthenticator();
});

class AppLockState {
  const AppLockState({
    this.isUnlocked = false,
    this.isBusy = false,
    this.errorMessage,
  });

  final bool isUnlocked;
  final bool isBusy;
  final String? errorMessage;

  AppLockState copyWith({
    bool? isUnlocked,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppLockState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AppLockController extends Notifier<AppLockState> {
  @override
  AppLockState build() => const AppLockState();

  Future<bool> authenticate() async {
    if (state.isBusy) return state.isUnlocked;
    state = state.copyWith(isBusy: true, clearError: true);
    final auth = ref.read(biometricAuthenticatorProvider);

    try {
      final supported = await auth.isDeviceSupported();
      if (!supported) {
        state = state.copyWith(
          isBusy: false,
          errorMessage:
              'No fingerprint, PIN or screen lock is set up on this device.',
        );
        return false;
      }

      final ok = await auth.authenticate(
        localizedReason: 'Unlock Hisaab to see your money',
      );
      if (ok) {
        state = state.copyWith(
          isUnlocked: true,
          isBusy: false,
          clearError: true,
        );
        return true;
      }

      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Could not verify it is you. Try again.',
      );
      return false;
    } on PlatformException {
      state = state.copyWith(
        isBusy: false,
        errorMessage:
            'The unlock prompt could not open. Try again or use your device PIN.',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        errorMessage:
            'The unlock prompt could not open. Try again or use your device PIN.',
      );
      return false;
    }
  }

  void lock() {
    state = state.copyWith(isUnlocked: false, clearError: true);
  }

  void markUnlocked() {
    state = state.copyWith(isUnlocked: true, isBusy: false, clearError: true);
  }
}

final appLockControllerProvider =
    NotifierProvider<AppLockController, AppLockState>(AppLockController.new);
