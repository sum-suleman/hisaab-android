import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/app_settings.dart';
import '../providers/database_providers.dart';
import 'google_auth_gateway.dart';

class AuthState {
  const AuthState({
    required this.settings,
    this.busy = false,
  });

  final AppSettings settings;
  final bool busy;

  bool get isAuthenticated => settings.isAuthenticated;
  String get displayName => settings.displayName;
  String get email => settings.email;
  String? get photoUrl => settings.photoUrl;
  bool get isGoogleUser => settings.authProvider == 'google';

  AuthState copyWith({AppSettings? settings, bool? busy}) {
    return AuthState(
      settings: settings ?? this.settings,
      busy: busy ?? this.busy,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final asyncSettings = ref.watch(_settingsProvider);
    return AuthState(
      settings: asyncSettings.asData?.value ?? const AppSettings(),
    );
  }

  HisaabGoogleAuthGateway get _google => ref.read(googleAuthGatewayProvider);

  Future<AppSettings> _current() async {
    return ref.read(transactionRepositoryProvider).watchSettings().first;
  }

  Future<void> _persist(AppSettings settings) async {
    await ref.read(transactionRepositoryProvider).updateSettings(settings);
    state = state.copyWith(settings: settings, busy: false);
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(busy: true);
    try {
      final account = await _google.signIn();
      final current = await _current();
      await _persist(
        current.copyWith(
          displayName: account.displayName,
          email: account.email,
          photoUrl: account.photoUrl,
          authProvider: 'google',
          isAuthenticated: true,
          emailVerified: true,
        ),
      );
    } catch (error) {
      state = state.copyWith(busy: false);
      if (error is HisaabAuthException) rethrow;
      throw HisaabAuthException(
        'Google sign-in failed. Use email or continue as a guest.',
      );
    }
  }

  Future<void> continueAsGuest() async {
    state = state.copyWith(busy: true);
    final current = await _current();
    await _persist(
      current.copyWith(
        displayName: 'Guest',
        email: '',
        photoUrl: null,
        authProvider: 'guest',
        isAuthenticated: true,
        emailVerified: false,
      ),
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(busy: true);
    try {
      final current = await _current();
      final storedEmail = current.email.trim().toLowerCase();
      final incoming = email.trim().toLowerCase();
      if (current.authProvider != 'email' ||
          storedEmail != incoming ||
          current.passwordHash == null) {
        throw HisaabAuthException(
          'No local email account found. Create one, use Google, or continue as a guest.',
        );
      }
      if (current.passwordHash != _hashPassword(incoming, password)) {
        throw HisaabAuthException('Incorrect email or password.');
      }
      await _persist(
        current.copyWith(
          isAuthenticated: true,
          authProvider: 'email',
          email: incoming,
        ),
      );
    } catch (error) {
      state = state.copyWith(busy: false);
      rethrow;
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(busy: true);
    final incoming = email.trim().toLowerCase();
    final current = await _current();
    await _persist(
      current.copyWith(
        displayName: incoming.split('@').first,
        email: incoming,
        photoUrl: null,
        authProvider: 'email',
        isAuthenticated: false,
        emailVerified: false,
        passwordHash: _hashPassword(incoming, password),
      ),
    );
  }

  Future<String> sendResetOtp(String email) async {
    final incoming = email.trim().toLowerCase();
    final current = await _current();
    if (current.authProvider == 'email' &&
        current.email.trim().toLowerCase() != incoming) {
      throw HisaabAuthException('That email does not match the saved account.');
    }
    final otp = (Random.secure().nextInt(900000) + 100000).toString();
    await _persist(
      current.copyWith(
        email: incoming.isEmpty ? current.email : incoming,
        pendingOtp: otp,
      ),
    );
    return otp;
  }

  Future<void> resetPassword({
    required String otp,
    required String newPassword,
  }) async {
    state = state.copyWith(busy: true);
    try {
      final current = await _current();
      if (current.pendingOtp == null || current.pendingOtp != otp) {
        throw HisaabAuthException('That 6-digit code is incorrect or expired.');
      }
      final email = current.email.trim().toLowerCase();
      await _persist(
        current.copyWith(
          passwordHash: _hashPassword(email, newPassword),
          pendingOtp: null,
          authProvider: 'email',
          isAuthenticated: false,
        ),
      );
    } catch (error) {
      state = state.copyWith(busy: false);
      rethrow;
    }
  }

  Future<void> resendVerification() async {
    final current = await _current();
    if (current.authProvider != 'email' || current.email.isEmpty) {
      throw HisaabAuthException('Create an email account before requesting verification.');
    }
    // Verification delivery is provided by the configured email service.
  }

  Future<void> markEmailVerified() async {
    final current = await _current();
    await _persist(
      current.copyWith(
        emailVerified: true,
        isAuthenticated: true,
        authProvider: 'email',
      ),
    );
  }

  Future<void> signOut() async {
    if (state.settings.authProvider == 'google') {
      await _google.signOut();
    }
    final current = await _current();
    await _persist(
      current.copyWith(
        isAuthenticated: false,
        authProvider:
            current.authProvider == 'guest' ? 'none' : current.authProvider,
      ),
    );
  }

  Future<void> deleteAccountAndData() async {
    await _google.signOut();
    await ref.read(transactionRepositoryProvider).clearAllData();
    state = const AuthState(settings: AppSettings());
  }

  Future<bool> openMailApp(String email) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email.trim(),
    );
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    return false;
  }

  static String _hashPassword(String email, String password) {
    return sha256.convert(utf8.encode('$email::$password::hisaab')).toString();
  }
}

final _settingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(transactionRepositoryProvider).watchSettings();
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
