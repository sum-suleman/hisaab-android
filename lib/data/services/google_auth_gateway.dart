import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

class HisaabAuthException implements Exception {
  HisaabAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GoogleAccountSnapshot {
  const GoogleAccountSnapshot({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
}

/// Isolates native Google Sign-In so tests can inject a fake.
abstract class HisaabGoogleAuthGateway {
  Future<GoogleAccountSnapshot> signIn();

  Future<void> signOut();

  /// OAuth headers for Drive. Returns null when the user is not Google-signed-in.
  Future<Map<String, String>?> authorizationHeaders({bool promptIfNecessary});
}

const List<String> kGoogleDriveScopes = <String>[
  drive.DriveApi.driveFileScope,
  drive.DriveApi.driveAppdataScope,
];

class GoogleSignInAuthGateway implements HisaabGoogleAuthGateway {
  GoogleSignInAuthGateway({GoogleSignIn? client})
      : _client = client ?? GoogleSignIn.instance;

  final GoogleSignIn _client;
  Future<void>? _init;
  GoogleSignInAccount? _account;

  Future<void> _ensureInitialized() {
    return _init ??= _client.initialize(serverClientId: const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID', defaultValue: '194215986056-hv5fo6v98iccnsn2qu59hm5ikh5lp8ov.apps.googleusercontent.com'));
  }

  @override
  Future<GoogleAccountSnapshot> signIn() async {
    try {
      await _ensureInitialized();
      final account = await _client.authenticate(
        scopeHint: kGoogleDriveScopes,
      );
      _account = account;
      return GoogleAccountSnapshot(
        id: account.id,
        email: account.email,
        displayName: (account.displayName ?? '').trim().isEmpty
            ? account.email.split('@').first
            : account.displayName!.trim(),
        photoUrl: account.photoUrl,
      );
    } on GoogleSignInException catch (error) {
      throw HisaabAuthException(_messageFor(error));
    } on PlatformException catch (error) {
      throw HisaabAuthException(
        'Google Sign-In is unavailable (${error.code}). Use email or continue as a guest.',
      );
    } on MissingPluginException {
      throw HisaabAuthException(
        'Google Play Services is not available. Use email or continue as a guest.',
      );
    } catch (error) {
      throw HisaabAuthException(
        'Google sign-in failed. Use email or continue as a guest. ($error)',
      );
    }
  }

  String _messageFor(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Google sign-in was cancelled.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Google sign-in was interrupted. Try again.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google Sign-In UI is unavailable. Use email or continue as a guest.';
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Sign-In is not configured yet. Use email or continue as a guest.';
      default:
        return error.description ??
            'Google sign-in failed. Use email or continue as a guest.';
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await _client.signOut();
    } catch (_) {
      // Local session is cleared regardless of native sign-out success.
    }
    _account = null;
  }

  @override
  Future<Map<String, String>?> authorizationHeaders({
    bool promptIfNecessary = false,
  }) async {
    try {
      await _ensureInitialized();
      var account = _account;
      if (account == null) {
        account = await _client.attemptLightweightAuthentication();
        _account = account;
      }
      if (account == null) return null;
      return await account.authorizationClient.authorizationHeaders(
        kGoogleDriveScopes,
        promptIfNecessary: promptIfNecessary,
      );
    } catch (_) {
      return null;
    }
  }
}

class FakeGoogleAuthGateway implements HisaabGoogleAuthGateway {
  FakeGoogleAuthGateway({
    this.account = const GoogleAccountSnapshot(
      id: 'google-test-user',
      email: 'suleman@hisaab.app',
      displayName: 'Suleman Shahzad',
      photoUrl: 'https://example.com/avatar.png',
    ),
    this.throwOnSignIn,
    this.headers,
  });

  GoogleAccountSnapshot? account;
  HisaabAuthException? throwOnSignIn;
  Map<String, String>? headers;
  bool signedIn = false;

  @override
  Future<GoogleAccountSnapshot> signIn() async {
    final error = throwOnSignIn;
    if (error != null) throw error;
    final snapshot = account;
    if (snapshot == null) {
      throw HisaabAuthException(
        'Google Sign-In is not configured yet. Use email or continue as a guest.',
      );
    }
    signedIn = true;
    return snapshot;
  }

  @override
  Future<void> signOut() async {
    signedIn = false;
  }

  @override
  Future<Map<String, String>?> authorizationHeaders({
    bool promptIfNecessary = false,
  }) async {
    if (!signedIn) return null;
    return headers;
  }
}

final googleAuthGatewayProvider = Provider<HisaabGoogleAuthGateway>((ref) {
  return GoogleSignInAuthGateway();
});
