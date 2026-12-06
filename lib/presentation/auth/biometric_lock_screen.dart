import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/theme/app_theme.dart';
import '../common/hisaab_logo.dart';
import '../common/hisaab_widgets.dart';

/// App-launch security screen: fingerprint / biometric prompt with a
/// "Use Device PIN/Password" fallback. Calls [onUnlocked] on success.
class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({
    super.key,
    required this.onUnlocked,
    this.showSimulateUnlock = false,
  });

  final VoidCallback onUnlocked;

  /// Shows a small "Simulate unlock" button for emulators and desktop
  /// inspection. Keep false in production builds.
  final bool showSimulateUnlock;

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen>
    with SingleTickerProviderStateMixin {
  final LocalAuthentication _auth = LocalAuthentication();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  bool _busy = false;
  String? _message;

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

  /// Opens the system unlock prompt. By default Android offers the enrolled
  /// biometric first and lets the user fall back to the device PIN, pattern
  /// or password, so one call serves both the fingerprint button and the
  /// "Use Device PIN/Password" button.
  Future<void> _authenticate() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        if (mounted) {
          setState(() {
            _message =
                'No fingerprint, PIN or screen lock is set up on this device.';
          });
        }
        return;
      }
      // HOOK: Connect to Riverpod provider (appLockControllerProvider.unlock)
      final authenticated = await _auth.authenticate(
        localizedReason: 'Unlock Hisaab to see your money',
      );
      if (!mounted) return;
      if (authenticated) {
        widget.onUnlocked();
      } else {
        setState(() => _message = 'Could not verify it is you. Try again.');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message =
              'The unlock prompt could not open. Try again or use your device PIN.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;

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
                        if (_message != null) ...[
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
                              _message!,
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
                      onPressed: _busy ? null : _authenticate,
                      label: const Text('Use Device PIN/Password'),
                    ),
                    if (widget.showSimulateUnlock)
                      TextButton(
                        onPressed: widget.onUnlocked,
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