import '../models/app_settings.dart';
import '../models/app_transaction.dart';
import '../models/expense_category.dart';
import '../models/transaction_source.dart';

/// Raw incoming SMS or banking app notification event captured on Android.
class RawFinancialAlert {
  const RawFinancialAlert({
    required this.source,
    required this.body,
    required this.receivedAt,
    this.sender,
    this.packageName,
    this.title,
  });

  final TransactionSource source;

  /// SMS sender ID/shortcode (e.g. "8558", "Meezan", "HBL").
  final String? sender;

  /// Android package name for notifications (e.g. "com.sadapay.app").
  final String? packageName;

  /// Optional notification title (e.g. "Al-Fatah" or "SadaPay").
  final String? title;

  /// Full SMS or notification body text.
  final String body;

  final DateTime receivedAt;
}

class _MerchantRule {
  const _MerchantRule({
    required this.keywords,
    required this.cleanName,
    required this.category,
    required this.defaultItem,
  });

  final List<String> keywords;
  final String cleanName;
  final ExpenseCategory category;
  final String defaultItem;
}

/// Pure-Dart Pakistani Bank SMS & Notification Parser Engine.
///
/// Enforces sender/package allowlists, filters out OTPs and failed alerts,
/// avoids balance-amount false positives, normalizes PKR amounts, and scores
/// merchant confidence for low-confidence review routing.
class PakistaniBankParser {
  const PakistaniBankParser();

  static final RegExp _otpOrNoiseRegex = RegExp(
    r'\b(otp|one[\s-]?time[\s-]?password|verification\s+code|passcode|pin(?:\s+code)?|do\s+not\s+share)\b',
    caseSensitive: false,
  );

  static final RegExp _failedOrDeclinedRegex = RegExp(
    r'\b(declined|unsuccessful|failed|insufficient\s+(?:funds|balance)|invalid\s+pin|rejected)\b',
    caseSensitive: false,
  );

  static final RegExp _balanceClauseRegex = RegExp(
    r'(?:avail(?:able)?\.?\s*bal(?:ance)?|rem(?:aining)?\s*bal(?:ance)?|current\s*bal(?:ance)?|new\s*bal(?:ance)?)[:\s-]*(?:rs\.?|pkr)?\s*[0-9,]+(?:\.[0-9]{1,2})?',
    caseSensitive: false,
  );

  static final RegExp _amountRegex = RegExp(
    r'(?:rs\.?|pkr\.?)\s*([0-9]{1,3}(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)(?:/-)?',
    caseSensitive: false,
  );

  static final RegExp _suffixAmountRegex = RegExp(
    r'([0-9]{1,3}(?:,[0-9]{3})*(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)\s*(?:rs\.?|pkr\.?)\b',
    caseSensitive: false,
  );

  static final RegExp _creditRegex = RegExp(
    r'\b(credited|money\s+received|you\s+received|received|sent\s+you|deposited|ibft\s*(?:cr|from)|raast\s*(?:cr|payment\s+received)|salary|refund(?:ed)?|cashback|added(?:\s+to\s+your)?|funds\s+received|incoming\s+transfer)\b',
    caseSensitive: false,
  );

  static final RegExp _debitRegex = RegExp(
    r'\b(debited|money\s+sent|spent|paid|payment\s+of|sent|purchased|online\s+purchase|purchase|card\s+payment|pos|withdrawn|atm|transfer(?:red)?\s+(?:to|of)|ibft\s*(?:dr|to)|raast\s*(?:dr|transfer\s+to)|bill\s+payment|deducted)\b',
    caseSensitive: false,
  );

  static final RegExp _crypticPosRegex = RegExp(
    r'^(?:pos|ecom|txn|trx|tid|mid|atm|ibft|raast)[\s\-:0-9]',
    caseSensitive: false,
  );

  static const List<_MerchantRule> _knownMerchants = <_MerchantRule>[
    // Food & Groceries
    _MerchantRule(
      keywords: ['al-fatah', 'alfatah'],
      cleanName: 'Al-Fatah',
      category: ExpenseCategory.food,
      defaultItem: 'Groceries',
    ),
    _MerchantRule(
      keywords: ['imtiaz'],
      cleanName: 'Imtiaz Super Market',
      category: ExpenseCategory.food,
      defaultItem: 'Groceries',
    ),
    _MerchantRule(
      keywords: ['metro cash', 'metro'],
      cleanName: 'Metro',
      category: ExpenseCategory.food,
      defaultItem: 'Groceries',
    ),
    _MerchantRule(
      keywords: ['carrefour'],
      cleanName: 'Carrefour',
      category: ExpenseCategory.food,
      defaultItem: 'Groceries',
    ),
    _MerchantRule(
      keywords: ['jalal sons'],
      cleanName: 'Jalal Sons',
      category: ExpenseCategory.food,
      defaultItem: 'Groceries',
    ),
    _MerchantRule(
      keywords: ['foodpanda'],
      cleanName: 'Foodpanda',
      category: ExpenseCategory.food,
      defaultItem: 'Food Order',
    ),
    _MerchantRule(
      keywords: ['cheezious'],
      cleanName: 'Cheezious',
      category: ExpenseCategory.food,
      defaultItem: 'Meal Order',
    ),
    _MerchantRule(
      keywords: ['kfc'],
      cleanName: 'KFC',
      category: ExpenseCategory.food,
      defaultItem: 'Meal Order',
    ),
    _MerchantRule(
      keywords: ['mcdonald'],
      cleanName: "McDonald's",
      category: ExpenseCategory.food,
      defaultItem: 'Meal Order',
    ),
    _MerchantRule(
      keywords: ['savour'],
      cleanName: 'Savour Foods',
      category: ExpenseCategory.food,
      defaultItem: 'Meal Order',
    ),
    // Transport & Fuel
    _MerchantRule(
      keywords: ['pso'],
      cleanName: 'PSO Fuel Station',
      category: ExpenseCategory.transport,
      defaultItem: 'Fuel',
    ),
    _MerchantRule(
      keywords: ['shell'],
      cleanName: 'Shell Pakistan',
      category: ExpenseCategory.transport,
      defaultItem: 'Fuel',
    ),
    _MerchantRule(
      keywords: ['total parco', 'total'],
      cleanName: 'Total Parco',
      category: ExpenseCategory.transport,
      defaultItem: 'Fuel',
    ),
    _MerchantRule(
      keywords: ['attock'],
      cleanName: 'Attock Petroleum',
      category: ExpenseCategory.transport,
      defaultItem: 'Fuel',
    ),
    _MerchantRule(
      keywords: ['indrive'],
      cleanName: 'inDrive',
      category: ExpenseCategory.transport,
      defaultItem: 'Ride Fare',
    ),
    _MerchantRule(
      keywords: ['careem'],
      cleanName: 'Careem',
      category: ExpenseCategory.transport,
      defaultItem: 'Ride Fare',
    ),
    _MerchantRule(
      keywords: ['yango'],
      cleanName: 'Yango',
      category: ExpenseCategory.transport,
      defaultItem: 'Ride Fare',
    ),
    _MerchantRule(
      keywords: ['m-tag', 'mtag'],
      cleanName: 'M-Tag Recharge',
      category: ExpenseCategory.transport,
      defaultItem: 'Motorway Toll',
    ),
    // Bills & Utilities
    _MerchantRule(
      keywords: ['k-electric', 'kelectric'],
      cleanName: 'K-Electric',
      category: ExpenseCategory.bills,
      defaultItem: 'Electricity Bill',
    ),
    _MerchantRule(
      keywords: ['lesco'],
      cleanName: 'LESCO',
      category: ExpenseCategory.bills,
      defaultItem: 'Electricity Bill',
    ),
    _MerchantRule(
      keywords: ['iesco'],
      cleanName: 'IESCO',
      category: ExpenseCategory.bills,
      defaultItem: 'Electricity Bill',
    ),
    _MerchantRule(
      keywords: ['sngpl'],
      cleanName: 'SNGPL',
      category: ExpenseCategory.bills,
      defaultItem: 'Gas Bill',
    ),
    _MerchantRule(
      keywords: ['ssgc'],
      cleanName: 'SSGC',
      category: ExpenseCategory.bills,
      defaultItem: 'Gas Bill',
    ),
    _MerchantRule(
      keywords: ['ptcl'],
      cleanName: 'PTCL',
      category: ExpenseCategory.bills,
      defaultItem: 'Internet & Phone Bill',
    ),
    _MerchantRule(
      keywords: ['nayatel'],
      cleanName: 'Nayatel',
      category: ExpenseCategory.bills,
      defaultItem: 'Fiber Internet Bill',
    ),
    _MerchantRule(
      keywords: ['stormfiber'],
      cleanName: 'StormFiber',
      category: ExpenseCategory.bills,
      defaultItem: 'Fiber Internet Bill',
    ),
    // Shopping
    _MerchantRule(
      keywords: ['khaadi'],
      cleanName: 'Khaadi',
      category: ExpenseCategory.shopping,
      defaultItem: 'Clothing & Apparel',
    ),
    _MerchantRule(
      keywords: ['sapphire'],
      cleanName: 'Sapphire',
      category: ExpenseCategory.shopping,
      defaultItem: 'Clothing & Apparel',
    ),
    _MerchantRule(
      keywords: ['outfitters'],
      cleanName: 'Outfitters',
      category: ExpenseCategory.shopping,
      defaultItem: 'Clothing & Apparel',
    ),
    _MerchantRule(
      keywords: ['daraz'],
      cleanName: 'Daraz',
      category: ExpenseCategory.shopping,
      defaultItem: 'Online Order',
    ),
    // Health
    _MerchantRule(
      keywords: ['chughtai'],
      cleanName: 'Chughtai Lab',
      category: ExpenseCategory.health,
      defaultItem: 'Lab Diagnostics',
    ),
    _MerchantRule(
      keywords: ['shaukat khanum'],
      cleanName: 'Shaukat Khanum',
      category: ExpenseCategory.health,
      defaultItem: 'Medical Consultation',
    ),
    _MerchantRule(
      keywords: ['clinix'],
      cleanName: 'Clinix Pharmacy',
      category: ExpenseCategory.health,
      defaultItem: 'Pharmacy',
    ),
    _MerchantRule(
      keywords: ['fazal din'],
      cleanName: 'Fazal Din Pharma',
      category: ExpenseCategory.health,
      defaultItem: 'Pharmacy',
    ),
    _MerchantRule(
      keywords: ['servaid'],
      cleanName: 'Servaid Pharmacy',
      category: ExpenseCategory.health,
      defaultItem: 'Pharmacy',
    ),
    // Education
    _MerchantRule(
      keywords: ['urdu bazar'],
      cleanName: 'Urdu Bazar Books',
      category: ExpenseCategory.education,
      defaultItem: 'Course Books',
    ),
    _MerchantRule(
      keywords: ['readings'],
      cleanName: 'Readings',
      category: ExpenseCategory.education,
      defaultItem: 'Books & Stationery',
    ),
    _MerchantRule(
      keywords: ['liberty books'],
      cleanName: 'Liberty Books',
      category: ExpenseCategory.education,
      defaultItem: 'Books & Stationery',
    ),
  ];

  /// Validates allowlist membership for [alert] against [settings].
  static String normalizeSender(String raw) {
    final c = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s\-_]'), '');
    if (c.startsWith('+92') && c.length == 13) return '0${c.substring(3)}';
    if (c.startsWith('92') && c.length == 12) return '0${c.substring(2)}';
    return c;
  }

  static final RegExp _hasLettersRegex = RegExp(r'[a-zA-Z]');

  bool isAllowlisted(RawFinancialAlert alert, AppSettings settings) {
    if (alert.source == TransactionSource.sms) {
      final sender = normalizeSender(alert.sender ?? '');
      if (sender.isEmpty) return false;
      return settings.allowlistedSenders.any((allowed) {
        final entry = normalizeSender(allowed);
        if (entry.isEmpty) return false;
        if (entry == sender) return true;
        if (_hasLettersRegex.hasMatch(entry) &&
            entry.length >= 3 &&
            (sender.contains(entry) || entry.contains(sender))) {
          return true;
        }
        return false;
      });
    }
    if (alert.source == TransactionSource.notification) {
      final pkg = alert.packageName?.trim().toLowerCase() ?? '';
      if (pkg.isEmpty) return false;
      return settings.allowlistedPackages.any((allowedPackage) {
        final allowed = allowedPackage.trim().toLowerCase();
        if (allowed.isEmpty) return false;
        if (pkg == allowed || pkg.contains(allowed) || allowed.contains(pkg)) {
          return true;
        }
        return _knownPackageHints.any(
          (hint) => pkg.contains(hint) && allowed.contains(hint),
        );
      });
    }
    return false;
  }

  static const List<String> _knownPackageHints = <String>[
    'sadapay',
    'nayapay',
    'meezan',
    'jazzcash',
    'easypaisa',
    'hbl',
    'ubl',
    'alfalah',
    'mcb',
    'zindigi',
    'faysal',
    'askari',
    'abl',
  ];

  /// Attempts to parse [alert] into a normalized [AppTransaction].
  /// Returns `null` when the alert is non-allowlisted, an OTP/declined notice,
  /// or does not contain a valid PKR transaction amount.
  AppTransaction? parse(
    RawFinancialAlert alert, {
    AppSettings settings = const AppSettings(),
  }) {
    if (!isAllowlisted(alert, settings)) return null;

    final combinedText = [
      if (alert.title != null && alert.title!.trim().isNotEmpty)
        alert.title!.trim(),
      alert.body.trim(),
    ].join(' ');

    if (combinedText.isEmpty) return null;
    if (_otpOrNoiseRegex.hasMatch(combinedText)) return null;
    if (_failedOrDeclinedRegex.hasMatch(combinedText)) return null;
    if (!_creditRegex.hasMatch(combinedText) &&
        !_debitRegex.hasMatch(combinedText)) {
      return null;
    }

    // Strip available/remaining balance phrases before extracting transaction amount.
    final withoutBalance = combinedText.replaceAll(_balanceClauseRegex, ' ');
    final amountMatch =
        _amountRegex.firstMatch(withoutBalance) ??
        _suffixAmountRegex.firstMatch(withoutBalance);
    if (amountMatch == null) return null;

    final rawNumber = amountMatch.group(1)!.replaceAll(',', '');
    final parsedValue = double.tryParse(rawNumber);
    if (parsedValue == null || parsedValue <= 0) return null;

    final isCredit = _detectCredit(withoutBalance);
    final signedAmount = isCredit ? parsedValue : -parsedValue;

    final sourceDetail = _resolveSourceDetail(alert);
    final rawMerchant = _extractRawMerchant(alert);
    final classification = _classifyMerchant(
      rawMerchant: rawMerchant,
      fullText: withoutBalance,
      isCredit: isCredit,
    );

    final hash = computeMessageHash(alert);
    final now = alert.receivedAt;

    return AppTransaction(
      id: 'cap-$hash',
      shopName: classification.shopName,
      itemName: classification.itemName,
      rawMerchant: rawMerchant,
      amount: signedAmount,
      source: alert.source,
      sourceDetail: sourceDetail,
      category: classification.category,
      dateTime: alert.receivedAt,
      needsReview: classification.needsReview,
      confidenceScore: classification.confidenceScore,
      rawMessageHash: hash,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Deterministic FNV-1a 64-bit hex digest over normalized alert source,
  /// channel identity, normalized text, and a 5-minute timestamp bucket.
  String computeMessageHash(RawFinancialAlert alert) {
    final channel =
        (alert.source == TransactionSource.sms
            ? alert.sender
            : alert.packageName) ??
        '';
    final normalizedBody = alert.body.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    final fiveMinBucket =
        alert.receivedAt.toUtc().millisecondsSinceEpoch ~/ (5 * 60 * 1000);
    final payload =
        '${alert.source.storageKey}|${channel.trim().toLowerCase()}|$normalizedBody|$fiveMinBucket';

    var hash = BigInt.parse('cbf29ce484222325', radix: 16);
    final prime = BigInt.parse('100000001b3', radix: 16);
    final mask = BigInt.parse('ffffffffffffffff', radix: 16);

    for (final unit in payload.codeUnits) {
      hash = ((hash ^ BigInt.from(unit)) * prime) & mask;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }

  bool _detectCredit(String text) {
    final creditMatch = _creditRegex.firstMatch(text);
    if (creditMatch == null) return false;
    final debitMatch = _debitRegex.firstMatch(text);
    if (debitMatch == null) return true;
    return creditMatch.start <= debitMatch.start;
  }

  String _resolveSourceDetail(RawFinancialAlert alert) {
    final key =
        ((alert.source == TransactionSource.sms
                    ? alert.sender
                    : alert.packageName) ??
                '')
            .trim()
            .toLowerCase();

    if (key.contains('sadapay')) return 'SadaPay';
    if (key.contains('nayapay')) return 'NayaPay';
    if (key.contains('raqami') || key == '80040') return 'Raqami';
    if (key.contains('mashreq') || key == '8025') return 'Mashreq';
    if (key.contains('jazzcash') || key.contains('mobilinkcustomer')) {
      return 'JazzCash';
    }
    if (key.contains('easypaisa') || key.contains('phoenix') || key == '3737') {
      return 'EasyPaisa';
    }
    if (key == '8558') return 'JazzCash';
    if (key.contains('meezan') || key == '8079') return 'Meezan Bank';
    if (key.contains('hbl') || key == '4250' || key == '8425') return 'HBL';
    if (key.contains('ubl') || key == '8257') return 'UBL';
    if (key.contains('alfalah') || key == '8287') return 'Alfalah';
    if (key.contains('mcb') || key == '6222' || key == '8222') return 'MCB';
    if (key.contains('zindigi')) return 'Zindigi';
    if (key.contains('faysal') || key == '8756' || key == '9181') return 'Faysal Bank';
    if (key.contains('askari') || key == '8870' || key == '9779') return 'Askari Bank';
    if (key.contains('abl') || key.contains('allied') || key == '9080') return 'Allied Bank';
    if (key.contains('bankislami')) return 'BankIslami';
    return (alert.sender ?? alert.packageName ?? 'Bank').trim();
  }

  String? _extractRawMerchant(RawFinancialAlert alert) {
    final body = alert.body.trim();

    // 1. Structured IBFT / Raast descriptors (e.g. "IBFT CR TECHLOGIX")
    final ibftMatch = RegExp(
      r'\b((?:ibft|raast)\s*(?:cr|dr)?\s+[A-Za-z0-9][A-Za-z0-9\s\-\.&]{1,32}?)(?=\s+(?:on|dated|via|ref|trx|tid|avail|bal|from|to)\b|[.,;\n]|$)',
      caseSensitive: false,
    ).firstMatch(body);
    if (ibftMatch != null) {
      return _cleanCapturedFragment(ibftMatch.group(1)!);
    }

    // 2. "at <MERCHANT>" pattern (POS / card / wallet spend)
    final atMatch = RegExp(
      r'\bat\s+([A-Za-z0-9][A-Za-z0-9\s\-\.&\x27\/]{1,40}?)(?=\s+(?:on|dated|via|ref|trx|tid|avail|bal|from|using)\b|[.,;\n]|$)',
      caseSensitive: false,
    ).firstMatch(body);
    if (atMatch != null) {
      return _cleanCapturedFragment(atMatch.group(1)!);
    }

    // 3. "to <counterparty>" descriptors used by bank transfers and Raast.
    final toMatch = RegExp(
      r'\b(?:paid\s+to|sent\s+to|transfer(?:red)?\s+to|payment\s+to|to)\s+([A-Za-z0-9][A-Za-z0-9\s\-\.&\x27\/]{1,40}?)(?=\s+(?:on|dated|via|ref|trx|tid|avail|bal|from|a\/c|account|rs\.?|pkr\.?|for|amount)\b|[.,;\n]|$)',
      caseSensitive: false,
    ).firstMatch(body);
    if (toMatch != null) {
      return _cleanCapturedFragment(toMatch.group(1)!);
    }

    // 4. "from <SENDER>" descriptors used by Raast and IBFT credits.
    final fromMatch = RegExp(
      r'\b(?:received\s+from|from)\s+([A-Za-z0-9][A-Za-z0-9\s\-\.&\x27\/]{1,40}?)(?=\s+(?:on|dated|via|ref|trx|tid|avail|bal|to|in|rs\.?|pkr\.?|for|amount)\b|[.,;\n]|$)',
      caseSensitive: false,
    ).firstMatch(body);
    if (fromMatch != null) {
      return _cleanCapturedFragment(fromMatch.group(1)!);
    }

    // 4b. "<SENDER> sent you ..." pattern (e.g. SadaPay "SULEMAN SHAHZAD sent you PKR 170")
    final sentYouMatch = RegExp(
      r'(?:^|[.!?\n]\s*)([A-Za-z][A-Za-z0-9\s\-\.&\x27]{1,40}?)\s+sent\s+you\b',
      caseSensitive: false,
    ).firstMatch(body);
    if (sentYouMatch != null) {
      final candidate = _cleanCapturedFragment(sentYouMatch.group(1)!);
      if (candidate.isNotEmpty &&
          !RegExp(
            r'^(?:you|someone|a\s+user)$',
            caseSensitive: false,
          ).hasMatch(candidate)) {
        return candidate;
      }
    }

    // 5. Fallback to informative notification title when distinct from wallet name
    final title = alert.title?.trim();
    if (title != null && title.isNotEmpty) {
      final lowerTitle = title.toLowerCase();
      const genericTitles = {
        'sadapay',
        'nayapay',
        'jazzcash',
        'easypaisa',
        'meezan bank',
        'hbl mobile',
        'transaction alert',
        'payment alert',
      };
      if (!genericTitles.contains(lowerTitle)) {
        return _cleanCapturedFragment(title);
      }
    }

    return null;
  }

  String _cleanCapturedFragment(String raw) {
    return raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  ({
    String shopName,
    String itemName,
    ExpenseCategory category,
    bool needsReview,
    double confidenceScore,
  })
  _classifyMerchant({
    required String? rawMerchant,
    required String fullText,
    required bool isCredit,
  }) {
    final merchantText = (rawMerchant ?? '').trim();
    final searchHaystack =
        '${merchantText.toLowerCase()} ${fullText.toLowerCase()}';

    // Handle salary / payroll credits explicitly
    if (isCredit) {
      final isSalary = RegExp(
        r'\b(salary|payroll|techlogix|systems\s+ltd|netsol|stipend)\b',
        caseSensitive: false,
      ).hasMatch(searchHaystack);

      if (isSalary) {
        final employerMatch = RegExp(
          r'\b(techlogix|systems\s+ltd|netsol)\b',
          caseSensitive: false,
        ).firstMatch(searchHaystack);
        final employer = employerMatch != null
            ? _toTitleCase(employerMatch.group(1)!)
            : null;
        return (
          shopName: employer == null ? 'Salary Credit' : 'Salary · $employer',
          itemName: 'Monthly Salary',
          category: ExpenseCategory.income,
          needsReview: false,
          confidenceScore: 0.96,
        );
      }

      return (
        shopName: merchantText.isEmpty ? 'Incoming Transfer' : merchantText,
        itemName: 'Incoming Funds',
        category: ExpenseCategory.income,
        needsReview:
            merchantText.isEmpty || _crypticPosRegex.hasMatch(merchantText),
        confidenceScore: merchantText.isEmpty ? 0.50 : 0.85,
      );
    }

    // Flag cryptic POS / terminal / numeric strings for user review
    if (merchantText.isEmpty || _crypticPosRegex.hasMatch(merchantText)) {
      return (
        shopName: merchantText.isEmpty ? 'Unknown Merchant' : merchantText,
        itemName: 'Unlabeled Item',
        category: ExpenseCategory.shopping,
        needsReview: true,
        confidenceScore: 0.45,
      );
    }

    // Match against known Pakistani merchant dictionary
    final lowerMerchant = merchantText.toLowerCase();
    for (final rule in _knownMerchants) {
      for (final kw in rule.keywords) {
        if (lowerMerchant.contains(kw)) {
          final displayShop = lowerMerchant.contains('gulberg') && kw == 'pso'
              ? 'PSO Gulberg'
              : rule.cleanName;
          return (
            shopName: displayShop,
            itemName: rule.defaultItem,
            category: rule.category,
            needsReview: false,
            confidenceScore: 0.94,
          );
        }
      }
    }

    // Unrecognized non-cryptic merchant -> preserve merchant name & ask review
    return (
      shopName: merchantText,
      itemName: 'Unlabeled Item',
      category: ExpenseCategory.shopping,
      needsReview: true,
      confidenceScore: 0.60,
    );
  }

  String _toTitleCase(String input) {
    return input
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }
}
