import 'dart:convert';

/// Local user preferences, Safe-to-Spend targets, and privacy allowlists.
class AppSettings {
  const AppSettings({
    this.monthlyBudget = 80000,
    this.fixedBills = 12000,
    this.biometricLockEnabled = false,
    this.smsCaptureEnabled = false,
    this.notificationCaptureEnabled = false,
    this.onboardingCompleted = false,
    this.allowlistedSenders = defaultAllowlistedSenders,
    this.allowlistedPackages = defaultAllowlistedPackages,
    this.displayName = '',
    this.email = '',
    this.photoUrl,
    this.authProvider = 'none',
    this.isAuthenticated = false,
    this.storeRawText = false,
    this.passwordHash,
    this.pendingOtp,
    this.emailVerified = false,
    this.budgetAlertPrefsJson = '{}',
  });

  /// Verified Pakistani bank SMS shortcodes and sender IDs (allowlist-only).
  static const List<String> defaultAllowlistedSenders = <String>[
    '8079', // Meezan Bank
    '80040', // Raqami
    '4250', // HBL
    '8425', // HBL
    '8257', // UBL
    '6222', // MCB
    '8222', // MCB
    '8287', // Bank Alfalah
    '9080', // Allied Bank
    '8870', // Askari Bank
    '9779', // Askari Bank
    '8756', // Faysal Bank
    '9181', // Faysal Bank
    '8558', // JazzCash
    '3737', // Easypaisa
    '8025', // Mashreq
    'MeezanBank',
    'Meezan',
    'Raqami',
    'Mashreq',
    'MashreqBank',
    'HBL',
    'UBL',
    'MCB',
    'Alfalah',
    'AlliedBank',
    'ABL',
    'AskariBank',
    'FaysalBank',
    'BankIslami',
    'JazzCash',
    'Easypaisa',
  ];

  /// Reserved for future notification listener support.
  static const List<String> defaultAllowlistedPackages = <String>[];

  final int monthlyBudget;
  final int fixedBills;
  final bool biometricLockEnabled;
  final bool smsCaptureEnabled;
  final bool notificationCaptureEnabled;
  final bool onboardingCompleted;
  final List<String> allowlistedSenders;
  final List<String> allowlistedPackages;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String authProvider;
  final bool isAuthenticated;
  final bool storeRawText;
  final String? passwordHash;
  final String? pendingOtp;
  final bool emailVerified;
  final String budgetAlertPrefsJson;

  String encodeSendersJson() => jsonEncode(allowlistedSenders);

  String encodePackagesJson() => jsonEncode(allowlistedPackages);

  static List<String> decodeStringList(String rawJson, List<String> fallback) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } catch (_) {
      // Fall back to default allowlist if stored JSON is malformed.
    }
    return fallback;
  }

  static List<String> normalizeAllowlistedPackages(List<String> packages) {
    return List<String>.unmodifiable(packages);
  }

  AppSettings copyWith({
    int? monthlyBudget,
    int? fixedBills,
    bool? biometricLockEnabled,
    bool? smsCaptureEnabled,
    bool? notificationCaptureEnabled,
    bool? onboardingCompleted,
    List<String>? allowlistedSenders,
    List<String>? allowlistedPackages,
    String? displayName,
    String? email,
    Object? photoUrl = _unset,
    String? authProvider,
    bool? isAuthenticated,
    bool? storeRawText,
    Object? passwordHash = _unset,
    Object? pendingOtp = _unset,
    bool? emailVerified,
    String? budgetAlertPrefsJson,
  }) {
    return AppSettings(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      fixedBills: fixedBills ?? this.fixedBills,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      smsCaptureEnabled: smsCaptureEnabled ?? this.smsCaptureEnabled,
      notificationCaptureEnabled:
          notificationCaptureEnabled ?? this.notificationCaptureEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      allowlistedSenders: allowlistedSenders ?? this.allowlistedSenders,
      allowlistedPackages: allowlistedPackages ?? this.allowlistedPackages,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: identical(photoUrl, _unset)
          ? this.photoUrl
          : photoUrl as String?,
      authProvider: authProvider ?? this.authProvider,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      storeRawText: storeRawText ?? this.storeRawText,
      passwordHash: identical(passwordHash, _unset)
          ? this.passwordHash
          : passwordHash as String?,
      pendingOtp: identical(pendingOtp, _unset)
          ? this.pendingOtp
          : pendingOtp as String?,
      emailVerified: emailVerified ?? this.emailVerified,
      budgetAlertPrefsJson: budgetAlertPrefsJson ?? this.budgetAlertPrefsJson,
    );
  }
}

const Object _unset = Object();
