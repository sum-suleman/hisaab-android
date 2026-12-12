import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/app_lock_service.dart';
import '../common/hisaab_logo.dart';
import '../common/hisaab_widgets.dart';

/// App-launch security screen: fingerprint / biometric prompt with a
/// "Use Device PIN/Password" fallback. Calls [onUnlocked] on success.
class BiometricLockScreen extends ConsumerStatefulWidget {
  const BiometricLockScreen({
    super.key,
    required this.onUnlocked,
    this.showSimulateUnlock = false,
  });

  final VoidCallback onUnlocked;
  final bool showSimulateUnlock;

  @override
  ConsumerState<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends ConsumerState<BiometricLockScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _authenticate() async {
    final ok = await ref.read(appLockControllerProvider.notifier).authenticate();
    if (ok && mounted) {
      widget.onUnlocked();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final lockState = ref.watch(appLockControllerProvider);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const HisaabLockup(markSize: 30),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: _authenticate,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 1, end: 1.05).animate(
                              CurvedAnimation(
                                parent: _pulse,
                                curve: Curves.easeInOut,
                              ),
                            ),
                            child: Container(
                              width: 200,
                              height: 200,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.primaryContainer,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: c.primary.withValues(alpha: 0.28),
                                  width: 2,
                                ),
                              ),
                              child: Container(
                                width: 128,
                                height: 128,
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  shape: BoxShape.circle,
                                  boxShadow: HisaabShadows.glow(c.primary),
                                ),
                                child: Icon(
                                  Icons.fingerprint,
                                  size: 72,
                                  color: c.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text('Unlock Hisaab', style: s.headline),
                        const SizedBox(height: 6),
                        Text(
                          'Touch the fingerprint sensor to continue',
                          textAlign: TextAlign.center,
                          style: s.bodyL.copyWith(color: c.textMuted),
                        ),
                        if (lockState.errorMessage != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: c.expenseBg,
                              borderRadius:
                                  BorderRadius.circular(HisaabRadius.input),
                            ),
                            child: Text(
                              lockState.errorMessage!,
                              textAlign: TextAlign.center,
                              style: s.caption.copyWith(color: c.expense),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  children: [
                    HisaabSecondaryButton(
                      onPressed: lockState.isBusy ? null : _authenticate,
                      label: const Text('Use Device PIN/Password'),
                    ),
                    if (widget.showSimulateUnlock)
                      TextButton(
                        onPressed: () {
                          ref
                              .read(appLockControllerProvider.notifier)
                              .markUnlocked();
                          widget.onUnlocked();
                        },
                        child: const Text('Simulate unlock (inspector only)'),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 14,
                          color: c.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Your data is encrypted on this device',
                          style: s.caption.copyWith(color: c.textMuted),
                        ),
                      ],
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
