import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../common/hisaab_logo.dart';
import '../common/hisaab_widgets.dart';

/// Three-slide onboarding carousel (Automatic capture, Smart shop naming,
/// Safe to spend today). Calls [onFinished] on "Get Started" or "Skip".
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const int _slideCount = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _slideCount - 1) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final isLast = _page == _slideCount - 1;

    final slides = <_SlideData>[
      const _SlideData(
        title: 'Automatic capture',
        body:
            'Hisaab reads your Pakistani bank SMS alerts right on your phone and logs every transaction for you.',
        illustration: _CaptureIllustration(),
      ),
      const _SlideData(
        title: 'Smart shop naming',
        body:
            'Turn messy POS codes into permanent shop names. Add your own item labels like “Bike Fuel” and Hisaab remembers them.',
        illustration: _NamingIllustration(),
      ),
      const _SlideData(
        title: 'Safe to spend today',
        body:
            'See one clear daily spending limit, calculated from your budget, spending so far and fixed bills.',
        illustration: _SafeSpendIllustration(),
      ),
    ];

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                child: Row(
                  children: [
                    const HisaabLogoMark(size: 32),
                    const SizedBox(width: 10),
                    Text('Hisaab', style: s.titleM),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onFinished,
                      child: Text(
                        'Skip',
                        style: s.labelM.copyWith(color: c.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: slides.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) =>
                      _SlideView(data: slides[index]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slideCount; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? c.primary : c.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: HisaabPrimaryButton(
                  label: isLast ? 'Get Started' : 'Next',
                  onPressed: _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.title,
    required this.body,
    required this.illustration,
  });

  final String title;
  final String body;
  final Widget illustration;
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.data});

  final _SlideData data;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _IllustrationFrame(child: data.illustration)),
          const SizedBox(height: 24),
          Text(data.title, style: s.headline),
          const SizedBox(height: 10),
          Text(data.body, style: s.bodyL.copyWith(color: c.textMuted)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Mint rounded frame with soft decorative discs behind each illustration.
class _IllustrationFrame extends StatelessWidget {
  const _IllustrationFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final disc = c.card.withValues(alpha: 0.45);
    return ClipRRect(
      borderRadius: BorderRadius.circular(HisaabRadius.illustration),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              c.primaryContainer,
              c.card,
            ],
          ),
          borderRadius: BorderRadius.circular(HisaabRadius.illustration),
          border: Border.all(color: c.primary.withValues(alpha: 0.2)),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -70,
              top: -90,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(shape: BoxShape.circle, color: disc),
              ),
            ),
            Positioned(
              left: -90,
              bottom: -170,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: disc.withValues(alpha: 0.35),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(width: 318, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: HisaabShadows.card(Theme.of(context).brightness),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: c.onPrimary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: s.labelM.copyWith(fontSize: 12)),
                Text(
                  body,
                  style: s.caption.copyWith(color: c.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTransaction extends StatelessWidget {
  const _MiniTransaction({
    required this.initial,
    required this.avatarTint,
    required this.avatarInk,
    required this.shop,
    required this.item,
    required this.source,
    required this.amount,
  });

  final String initial;
  final Color avatarTint;
  final Color avatarInk;
  final String shop;
  final String item;
  final String source;
  final num amount;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(HisaabRadius.item),
        boxShadow: HisaabShadows.card(Theme.of(context).brightness),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: avatarTint, shape: BoxShape.circle),
            child: Text(initial, style: s.labelL.copyWith(color: avatarInk)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shop, style: s.labelL, maxLines: 1),
                Text(
                  item,
                  style: s.caption.copyWith(color: c.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.chip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    source,
                    style: s.overline.copyWith(color: c.textMuted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Pkr.signed(amount),
                style: s.labelL.copyWith(color: c.expense),
              ),
              Text('Today', style: s.caption.copyWith(color: c.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CaptureIllustration extends StatelessWidget {
  const _CaptureIllustration();

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _NotificationCard(
          icon: Icons.sms_rounded,
          title: 'HBL · SMS',
          body: 'Rs. 1,500 debited at PSO GULBERG LHR',
        ),
        const SizedBox(height: 10),
        const _NotificationCard(
          icon: Icons.sms_rounded,
          title: 'SadaPay · SMS',
          body: 'You paid Rs. 6,450 to Al-Fatah',
        ),
        Icon(Icons.keyboard_arrow_down_rounded, color: c.primary, size: 28),
        _MiniTransaction(
          initial: 'A',
          avatarTint: HisaabChartColors.foodTint,
          avatarInk: HisaabColors.light.primary,
          shop: 'Al-Fatah',
          item: 'Item: Monthly Groceries',
          source: 'SMS · SadaPay',
          amount: -6450,
        ),
      ],
    );
  }
}

class _NamingIllustration extends StatelessWidget {
  const _NamingIllustration();

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(HisaabRadius.item),
            boxShadow: HisaabShadows.card(Theme.of(context).brightness),
          ),
          child: Column(
            children: [
              Text(
                'BANK SAYS',
                style: s.overline.copyWith(color: c.textMuted, letterSpacing: 0.8),
              ),
              const SizedBox(height: 2),
              Text('POS 88321 LHR', style: s.titleM.copyWith(color: c.expense)),
            ],
          ),
        ),
        Icon(Icons.keyboard_arrow_down_rounded, color: c.primary, size: 28),
        _MiniTransaction(
          initial: 'P',
          avatarTint: HisaabChartColors.transportTint,
          avatarInk: HisaabChartColors.transportInk,
          shop: 'PSO Gulberg',
          item: 'Item: Bike Fuel',
          source: 'SMS · HBL',
          amount: -1500,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(HisaabRadius.chip),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_rounded, size: 16, color: c.primary),
              const SizedBox(width: 6),
              Text(
                'Remembered for future alerts',
                style: s.labelM.copyWith(fontSize: 12, color: c.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SafeSpendIllustration extends StatelessWidget {
  const _SafeSpendIllustration();

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final fg = c.onPrimary;

    Widget stat(String label, String value) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: s.caption.copyWith(color: c.textMuted)),
              const SizedBox(height: 2),
              Text(value, style: s.labelM),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(HisaabRadius.item),
            boxShadow: HisaabShadows.glow(c.primary),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Safe to Spend Today',
                      style: s.bodyM.copyWith(color: fg.withValues(alpha: 0.9)),
                    ),
                  ),
                  HisaabPill(
                    label: '14 days left',
                    background: fg.withValues(alpha: 0.2),
                    foreground: fg,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Rs. 1,850',
                    style: s.amount.copyWith(
                      color: fg,
                      fontSize: 32,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '/ day',
                    style: s.labelM.copyWith(color: fg.withValues(alpha: 0.8)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Your daily limit after budget, spending and fixed bills',
                style: s.caption.copyWith(
                  color: fg.withValues(alpha: 0.8),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'How is this calculated?',
                    style: s.labelM.copyWith(color: fg, fontSize: 12),
                  ),
                  Icon(Icons.expand_more_rounded, size: 16, color: fg),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            stat('Budget', 'Rs. 80,000'),
            const SizedBox(width: 8),
            stat('Spent', 'Rs. 42,100'),
            const SizedBox(width: 8),
            stat('Fixed bills', 'Rs. 12,000'),
          ],
        ),
      ],
    );
  }
}

/// Google Play compliant "Prominent Disclosure" shown before any SMS access
/// is requested.
class PrivacyDisclosureScreen extends StatelessWidget {
  const PrivacyDisclosureScreen({
    super.key,
    required this.onContinue,
    required this.onNotNow,
  });

  /// "Continue & Choose My Banks".
  final VoidCallback onContinue;

  /// "Not now" (no permissions are requested).
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Scaffold(
      body: AmbientBackground(
        glowOnRight: true,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: c.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shield_rounded,
                          size: 32,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      HisaabPill(
                        label: '100% On-Device Processing',
                        background: c.primaryContainer,
                        foreground: c.primary,
                        icon: Icons.verified_user_rounded,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your privacy comes first',
                        textAlign: TextAlign.center,
                        style: s.headline,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Before we continue, here is exactly what Hisaab reads and what it never touches.',
                        textAlign: TextAlign.center,
                        style: s.bodyL.copyWith(color: c.textMuted),
                      ),
                      const SizedBox(height: 20),
                      HisaabCard(
                        padding: const EdgeInsets.all(18),
                        borderColor: c.primary.withValues(alpha: 0.35),
                        child: Column(
                          children: [
                            _DisclosureRow(
                              icon: Icons.sms_rounded,
                              tint: c.primaryContainer,
                              ink: c.primary,
                              title: 'Reads ONLY SMS from sender IDs you choose',
                              body:
                                  'Such as 8558, MeezanBank, HBL, SadaPay, NayaPay. Processed on this device.',
                            ),
                            const SizedBox(height: 16),
                            _DisclosureRow(
                              icon: Icons.block_rounded,
                              tint: c.expenseBg,
                              ink: c.expense,
                              title: 'Never reads personal chats or OTPs',
                              body:
                                  'Messages from friends, family, WhatsApp and one-time passwords are ignored.',
                            ),
                            const SizedBox(height: 16),
                            _DisclosureRow(
                              icon: Icons.lock_rounded,
                              tint: c.expenseBg,
                              ink: c.expense,
                              title: 'Never uploads raw messages',
                              body:
                                  'Only amounts, shop names and categories you save are kept. Raw text stays on your phone.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'You can change allowed bank SMS senders anytime in Settings.',
                        textAlign: TextAlign.center,
                        style: s.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: [
                    HisaabPrimaryButton(
                      label: 'Continue & Choose My Banks',
                      onPressed: onContinue,
                    ),
                    const SizedBox(height: 10),
                    HisaabSecondaryButton(
                      label: const Text('Not now'),
                      onPressed: onNotNow,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisclosureRow extends StatelessWidget {
  const _DisclosureRow({
    required this.icon,
    required this.tint,
    required this.ink,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color tint;
  final Color ink;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: s.labelM.copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(body, style: s.caption.copyWith(color: c.textMuted)),
            ],
          ),
        ),
      ],
    );
  }
}
