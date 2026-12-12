import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/hisaab_export_service.dart';

import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';

/// Pakistani Rupee formatting: "Rs. 45,200", "−Rs. 6,450", "+Rs. 85,000".
abstract final class Pkr {
  static final NumberFormat _grouped = NumberFormat('#,##0', 'en_US');

  static String format(num value) => 'Rs. ${_grouped.format(value.round())}';

  static TextStyle amountStyle(
    BuildContext context, {
    TextStyle? base,
    Color? color,
  }) {
    return (base ?? context.ts.labelL).copyWith(
      fontFamily: HisaabTextStyles.amountFontFamily,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      color: color,
    );
  }

  static String signed(num value) {
    final sign = value < 0 ? '−' : '+';
    return '$sign${format(value.abs())}';
  }

  static String compact(num value) {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.round().toString();
  }
}

/// Elevated Material 3 card (24px radius, soft border + shadow).
class HisaabCard extends StatelessWidget {
  const HisaabCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = HisaabRadius.card,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: r,
        border: Border.all(
          color: (borderColor ?? c.border).withValues(alpha: 0.7),
        ),
        boxShadow: HisaabShadows.card(Theme.of(context).brightness),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Full-width primary button with the soft emerald glow from Figma.
class HisaabPrimaryButton extends StatelessWidget {
  const HisaabPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final enabled = onPressed != null && !loading;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HisaabRadius.button),
        boxShadow: enabled ? HisaabShadows.glow(c.primary) : const [],
      ),
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: FilledButton(
          onPressed: enabled ? onPressed : null,
          child: loading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: c.onPrimary,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Full-width outlined (secondary) button.
class HisaabSecondaryButton extends StatelessWidget {
  const HisaabSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final Widget label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            label,
          ],
        ),
      ),
    );
  }
}

/// Section heading with an optional trailing text (e.g. "This month").
class HisaabSectionTitle extends StatelessWidget {
  const HisaabSectionTitle({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Row(
      children: [
        Expanded(child: Text(title, style: s.titleM)),
        if (trailing != null)
          Text(trailing!, style: s.labelM.copyWith(color: c.primary)),
      ],
    );
  }
}

/// Small rounded pill (e.g. "14 days left", "Under budget", "Needs Review").
class HisaabPill extends StatelessWidget {
  const HisaabPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final s = context.ts;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(HisaabRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: s.labelM.copyWith(fontSize: 12, color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen background: soft Figma "ambient glow" at the top corner.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.glowOnRight = false,
  });

  final Widget child;
  final bool glowOnRight;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final alpha = context.isDarkMode ? 0.10 : 0.08;
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: c.bg)),
        Positioned(
          top: -150,
          left: glowOnRight ? null : -120,
          right: glowOnRight ? -120 : null,
          child: IgnorePointer(
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    c.primary.withValues(alpha: alpha),
                    c.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Export targets shown in the dashboard export bar and quick-export sheet.
enum ExportFormat { csv, excel, googleDrive }

extension ExportFormatX on ExportFormat {
  String get label => switch (this) {
    ExportFormat.csv => 'Export CSV',
    ExportFormat.excel => 'Excel (.xlsx)',
    ExportFormat.googleDrive => 'Save to Google Drive',
  };

  IconData get icon => switch (this) {
    ExportFormat.csv => Icons.description_rounded,
    ExportFormat.excel => Icons.grid_on_rounded,
    ExportFormat.googleDrive => Icons.cloud_upload_rounded,
  };

  String get hint => switch (this) {
    ExportFormat.csv => 'Plain .csv file you can open anywhere',
    ExportFormat.excel => 'Formatted .xlsx workbook with category totals',
    ExportFormat.googleDrive => 'Back up your data to your Google Drive',
  };
}

/// Executes CSV, Excel (.xlsx), or Google Drive backup via [exportServiceProvider].
Future<void> triggerExport(BuildContext context, ExportFormat format) async {
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    final result = await container.read(exportServiceProvider).export(format);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(result.summaryMessage)));
  } catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Export failed: $error')));
  }
}

/// Bottom sheet opened by the quick Export button in the top bar.
Future<void> showExportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final c = sheetContext.hc;
      final s = sheetContext.ts;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Export & backup', style: s.titleL),
              const SizedBox(height: 4),
              Text(
                'Choose where your transactions go.',
                style: s.bodyM.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: 12),
              for (final format in ExportFormat.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(format.icon, color: c.primary, size: 22),
                  ),
                  title: Text(format.label, style: s.labelL),
                  subtitle: Text(
                    format.hint,
                    style: s.caption.copyWith(color: c.textMuted),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    triggerExport(context, format);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
