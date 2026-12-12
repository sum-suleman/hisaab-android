import 'package:flutter/material.dart';

/// Colour tokens extracted from the Figma variable collection "Hisaab/Colors"
/// (Light + Dark modes). Read them anywhere with `context.hc`.
@immutable
class HisaabColors extends ThemeExtension<HisaabColors> {
  const HisaabColors({
    required this.bg,
    required this.card,
    required this.chip,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.primary,
    required this.accent,
    required this.onPrimary,
    required this.primaryContainer,
    required this.income,
    required this.expense,
    required this.warning,
    required this.critical,
    required this.review,
    required this.reviewBg,
    required this.expenseBg,
  });

  final Color bg;
  final Color card;
  final Color chip;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color primary;
  final Color accent;
  final Color onPrimary;
  final Color primaryContainer;
  final Color income;
  final Color expense;
  final Color warning;
  final Color critical;
  final Color review;
  final Color reviewBg;
  final Color expenseBg;

  static const HisaabColors light = HisaabColors(
    bg: Color(0xFFF6F8F7),
    card: Color(0xFFFFFFFF),
    chip: Color(0xFFECF2EF),
    border: Color(0xFFDCE5E1),
    text: Color(0xFF172522),
    textMuted: Color(0xFF6A7A75),
    primary: Color(0xFF0B3B2E),
    accent: Color(0xFF10B981),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCF2ED),
    income: Color(0xFF10A875),
    expense: Color(0xFFCE5262),
    warning: Color(0xFFD99522),
    critical: Color(0xFFC93D55),
    review: Color(0xFFE5A53D),
    reviewBg: Color(0xFFFCF1DB),
    expenseBg: Color(0xFFFBE8E5),
  );

  static const HisaabColors dark = HisaabColors(
    bg: Color(0xFF0A100F),
    card: Color(0xFF121B19),
    chip: Color(0xFF1B2723),
    border: Color(0xFF293832),
    text: Color(0xFFEAF2EE),
    textMuted: Color(0xFF95A79F),
    primary: Color(0xFF10B981),
    accent: Color(0xFF34D399),
    onPrimary: Color(0xFF06291E),
    primaryContainer: Color(0xFF17392D),
    income: Color(0xFF34D399),
    expense: Color(0xFFFF7180),
    warning: Color(0xFFF2B84B),
    critical: Color(0xFFFF7180),
    review: Color(0xFFEBB65C),
    reviewBg: Color(0xFF37311F),
    expenseBg: Color(0xFF3A2527),
  );

  @override
  HisaabColors copyWith({
    Color? bg,
    Color? card,
    Color? chip,
    Color? border,
    Color? text,
    Color? textMuted,
    Color? primary,
    Color? accent,
    Color? onPrimary,
    Color? primaryContainer,
    Color? income,
    Color? expense,
    Color? warning,
    Color? critical,
    Color? review,
    Color? reviewBg,
    Color? expenseBg,
  }) {
    return HisaabColors(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      chip: chip ?? this.chip,
      border: border ?? this.border,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      accent: accent ?? this.accent,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      warning: warning ?? this.warning,
      critical: critical ?? this.critical,
      review: review ?? this.review,
      reviewBg: reviewBg ?? this.reviewBg,
      expenseBg: expenseBg ?? this.expenseBg,
    );
  }

  @override
  HisaabColors lerp(ThemeExtension<HisaabColors>? other, double t) {
    if (other is! HisaabColors) return this;
    return HisaabColors(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      critical: Color.lerp(critical, other.critical, t)!,
      review: Color.lerp(review, other.review, t)!,
      reviewBg: Color.lerp(reviewBg, other.reviewBg, t)!,
      expenseBg: Color.lerp(expenseBg, other.expenseBg, t)!,
    );
  }
}

/// Calm category palette used by the donut chart, legends and avatars.
abstract final class HisaabChartColors {
  static const Color food = Color(0xFF4DB6A0);
  static const Color transport = Color(0xFF6FA8DC);
  static const Color bills = Color(0xFF9B8FD6);
  static const Color shopping = Color(0xFFE5A95C);
  static const Color health = Color(0xFFE589A8);
  static const Color education = Color(0xFF7C8FE0);

  // Soft avatar / icon-tile tints used in transaction rows and budget cards.
  static const Color foodTint = Color(0xFFDCF2ED);
  static const Color transportTint = Color(0xFFE2EEF9);
  static const Color transportInk = Color(0xFF3F7FB8);
  static const Color billsTint = Color(0xFFECE8F8);
  static const Color billsInk = Color(0xFF7A6BC4);
  static const Color incomeTint = Color(0xFFDFF3E7);
  static const Color deliveryTint = Color(0xFFFBE7EE);
  static const Color deliveryInk = Color(0xFFCC5C82);
}

/// Corner radii from the Figma file.
abstract final class HisaabRadius {
  static const double small = 8;
  static const double input = 12;
  static const double item = 16;
  static const double card = 16;
  static const double hero = 24;
  static const double illustration = 32;
  static const double sheet = 32;
  static const double nav = 28;
  static const double button = 26;
  static const double chip = 999;
}

/// Spacing from the Figma file (4px base grid, 20px screen padding).
abstract final class HisaabSpacing {
  static const double screen = 20;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Elevation styles ("Hisaab/Elevation/*" effect styles in Figma).
abstract final class HisaabShadows {
  static List<BoxShadow> card(Brightness brightness) {
    if (brightness == Brightness.dark) return const <BoxShadow>[];
    return const <BoxShadow>[
      BoxShadow(
        color: Color(0x0F0F172A),
        blurRadius: 20,
        spreadRadius: -2,
        offset: Offset(0, 6),
      ),
      BoxShadow(color: Color(0x0A0F172A), blurRadius: 2, offset: Offset(0, 1)),
    ];
  }

  static List<BoxShadow> glow(Color primary, {double alpha = 0.28}) {
    return <BoxShadow>[
      BoxShadow(
        color: primary.withValues(alpha: alpha),
        blurRadius: 22,
        spreadRadius: -6,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static const List<BoxShadow> nav = <BoxShadow>[
    BoxShadow(color: Color(0x120F172A), blurRadius: 16, offset: Offset(0, -4)),
  ];

  static const List<BoxShadow> sheet = <BoxShadow>[
    BoxShadow(color: Color(0x290F172A), blurRadius: 36, offset: Offset(0, -10)),
  ];
}

/// Typography scale ("Hisaab/*" text styles in Figma). Plus Jakarta Sans.
class HisaabTextStyles {
  const HisaabTextStyles(this.colors);

  final HisaabColors colors;

  static const String fontFamily = 'PlusJakartaSans';
  static const String amountFontFamily = 'JetBrainsMono';
  static const List<String> fontFallback = <String>['Inter', 'Roboto'];

  TextStyle _style(
    double size,
    FontWeight weight,
    double lineHeight,
    double trackingPercent, {
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallback,
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      letterSpacing: size * trackingPercent / 100,
      color: colors.text,
      fontFeatures: tabular
          ? const <FontFeature>[FontFeature.tabularFigures()]
          : null,
    );
  }

  /// Display / Amount: 40 / Bold / 52 / -3% (tabular figures).
  TextStyle get amount => _style(40, FontWeight.w700, 52, -3, tabular: true);

  /// Headline: 26 / Bold / 34 / -2%.
  TextStyle get headline => _style(26, FontWeight.w700, 34, -2, tabular: true);

  /// Title L: 20 / Bold / 26 / -1.2%.
  TextStyle get titleL => _style(20, FontWeight.w700, 26, -1.2, tabular: true);

  /// Title M: 17 / Bold / 22 / -0.6%.
  TextStyle get titleM => _style(17, FontWeight.w700, 22, -0.6, tabular: true);

  /// Label L: 16 / SemiBold / 21.
  TextStyle get labelL => _style(16, FontWeight.w600, 21, 0, tabular: true);

  /// Body L: 15 / Regular / 20.
  TextStyle get bodyL => _style(15, FontWeight.w400, 20, 0);

  /// Label M: 13 / SemiBold / 17.
  TextStyle get labelM => _style(13, FontWeight.w600, 17, 0, tabular: true);

  /// Body M: 13 / Regular / 17.
  TextStyle get bodyM => _style(13, FontWeight.w400, 17, 0);

  /// Caption: 12 / Regular / 16.
  TextStyle get caption => _style(12, FontWeight.w400, 16, 0);

  /// Overline: 11 / Medium / 14.
  TextStyle get overline => _style(11, FontWeight.w500, 14, 0);

  TextTheme get textTheme => TextTheme(
    displayLarge: amount,
    headlineMedium: headline,
    titleLarge: titleL,
    titleMedium: titleM,
    labelLarge: labelL,
    bodyLarge: bodyL,
    labelMedium: labelM,
    bodyMedium: bodyM,
    bodySmall: caption,
    labelSmall: overline,
  );
}

extension HisaabTextStyleX on TextStyle {
  /// Turns on tabular (monospaced) figures, used for every Rs. amount.
  TextStyle get tabular =>
      copyWith(fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]);
}

extension HisaabContextX on BuildContext {
  HisaabColors get hc {
    final theme = Theme.of(this);
    return theme.extension<HisaabColors>() ??
        (theme.brightness == Brightness.dark
            ? HisaabColors.dark
            : HisaabColors.light);
  }

  HisaabTextStyles get ts => HisaabTextStyles(hc);

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

/// Shared text-field decoration matching the Figma inputs
/// (16px radius, card fill, 1px border, primary focus ring).
abstract final class HisaabInput {
  static InputDecoration decoration(
    BuildContext context, {
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? errorText,
  }) {
    final c = context.hc;
    final s = context.ts;
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabRadius.input),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: s.bodyL.copyWith(color: c.textMuted),
      errorText: errorText,
      errorStyle: s.caption.copyWith(color: c.critical),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      prefixIconColor: c.textMuted,
      suffixIconColor: c.textMuted,
      filled: true,
      fillColor: c.card,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(c.border),
      enabledBorder: border(c.border),
      focusedBorder: border(c.primary, 1.5),
      errorBorder: border(c.critical),
      focusedErrorBorder: border(c.critical, 1.5),
    );
  }
}

/// Builds the Material 3 light and dark themes from the Figma tokens.
abstract final class AppTheme {
  static final ThemeData light = _build(HisaabColors.light, Brightness.light);
  static final ThemeData dark = _build(HisaabColors.dark, Brightness.dark);

  static ThemeData _build(HisaabColors c, Brightness brightness) {
    final styles = HisaabTextStyles(c);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.primary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      secondaryContainer: c.chip,
      onSecondaryContainer: c.text,
      tertiary: c.review,
      onTertiary: c.text,
      error: c.critical,
      onError: Colors.white,
      errorContainer: c.expenseBg,
      onErrorContainer: c.expense,
      surface: c.card,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      outline: c.border,
      outlineVariant: c.border,
      surfaceContainerHighest: c.chip,
      surfaceContainerLow: c.card,
      surfaceContainer: c.card,
      shadow: Colors.black,
      scrim: Colors.black,
      surfaceTint: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      fontFamily: HisaabTextStyles.fontFamily,
      fontFamilyFallback: HisaabTextStyles.fontFallback,
      textTheme: styles.textTheme,
      extensions: <ThemeExtension<dynamic>>[c],
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisaabRadius.card),
          side: BorderSide(color: c.border.withValues(alpha: 0.7)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: styles.labelL,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          backgroundColor: c.card,
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          side: BorderSide(color: c.border),
          textStyle: styles.labelL,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          textStyle: styles.labelM,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          return states.contains(WidgetState.selected) ? c.onPrimary : c.card;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          return states.contains(WidgetState.selected) ? c.primary : c.border;
        }),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);
          return styles.caption.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? c.primary : c.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? c.primary : c.textMuted,
          );
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        modalBackgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.border,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(HisaabRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.text,
        contentTextStyle: styles.bodyM.copyWith(color: c.bg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisaabRadius.input),
        ),
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
