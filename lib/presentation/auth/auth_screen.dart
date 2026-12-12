import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/auth_controller.dart';
import '../../data/services/google_auth_gateway.dart';

import '../../core/theme/app_theme.dart';
import '../common/hisaab_logo.dart';
import '../common/hisaab_widgets.dart';

enum _Stage { credentials, verifyEmail, resetOtp }

enum _Mode { signIn, signUp }

/// Sign In / Sign Up, Email Verification and the Forgot Password flow
/// (6-digit email OTP + new password). Calls [onAuthenticated] on success.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, required this.onAuthenticated});

  final VoidCallback onAuthenticated;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  _Stage _stage = _Stage.credentials;
  _Mode _mode = _Mode.signIn;

  final TextEditingController _emailCtl = TextEditingController();
  final TextEditingController _passCtl = TextEditingController();
  final TextEditingController _newPassCtl = TextEditingController();
  final TextEditingController _confirmPassCtl = TextEditingController();

  bool _obscurePass = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _loading = false;

  String? _emailError;
  String? _passError;
  String? _otpError;
  String? _newPassError;
  String? _confirmError;
  String _otp = '';

  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _emailCtl.dispose();
    _passCtl.dispose();
    _newPassCtl.dispose();
    _confirmPassCtl.dispose();
    super.dispose();
  }

  // ---- helpers ----------------------------------------------------------

  bool _emailValid(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  String get _maskedEmail {
    final email = _emailCtl.text.trim();
    final at = email.indexOf('@');
    if (at <= 0) return 'your email';
    return '${email[0]}•••${email.substring(at)}';
  }

  String _formatSeconds(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  void _startCountdown(int seconds) {
    _timer?.cancel();
    setState(() => _secondsLeft = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          _secondsLeft = 0;
          timer.cancel();
        }
      });
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  int _strength(String password) {
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score;
  }

  // ---- actions ----------------------------------------------------------

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final email = _emailCtl.text.trim();
    final pass = _passCtl.text;
    final emailErr = _emailValid(email) ? null : 'Enter a valid email address';
    final passErr = pass.length >= 8 ? null : 'Use at least 8 characters';
    setState(() {
      _emailError = emailErr;
      _passError = passErr;
    });
    if (emailErr != null || passErr != null) return;

    setState(() => _loading = true);
    try {
      if (_mode == _Mode.signUp) {
        await ref.read(authControllerProvider.notifier).signUpWithEmail(
              email: email,
              password: pass,
            );
        if (!mounted) return;
        setState(() => _stage = _Stage.verifyEmail);
        _startCountdown(42);
      } else {
        await ref.read(authControllerProvider.notifier).signInWithEmail(
              email: email,
              password: pass,
            );
        if (mounted) widget.onAuthenticated();
      }
    } catch (error) {
      if (mounted) _toast(error is HisaabAuthException ? error.message : error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _continueWithGoogle() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (mounted) widget.onAuthenticated();
    } catch (error) {
      if (mounted) _toast(error is HisaabAuthException ? error.message : error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _forgotPassword() {
    final email = _emailCtl.text.trim();
    if (!_emailValid(email)) {
      setState(() => _emailError = 'Enter your email first, then tap Forgot Password');
      return;
    }
    ref.read(authControllerProvider.notifier).sendResetOtp(email).then((_) {
      if (!mounted) return;
      _beginResetOtp();
    }).catchError((Object error) {
      if (mounted) _toast(error is HisaabAuthException ? error.message : error.toString());
    });
  }

  void _beginResetOtp() {
    setState(() {
      _emailError = null;
      _otp = '';
      _otpError = null;
      _newPassCtl.clear();
      _confirmPassCtl.clear();
      _stage = _Stage.resetOtp;
    });
    _startCountdown(30);
  }

  Future<void> _resendLink() async {
    try {
      await ref.read(authControllerProvider.notifier).resendVerification();
      if (!mounted) return;
      _toast('Verification link requested.');
      _startCountdown(42);
    } catch (error) {
      if (mounted) _toast(error is HisaabAuthException ? error.message : error.toString());
    }
  }

  Future<void> _resendOtp() async {
    try {
      await ref.read(authControllerProvider.notifier).sendResetOtp(_emailCtl.text);
      if (!mounted) return;
      _toast('A new code is ready.');
      _startCountdown(30);
    } catch (error) {
      if (mounted) _toast(error is HisaabAuthException ? error.message : error.toString());
    }
  }

  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();
    final otpErr = _otp.length == 6 ? null : 'Enter the 6-digit code';
    final newErr =
        _strength(_newPassCtl.text) >= 2 && _newPassCtl.text.length >= 8
            ? null
            : 'Use 8+ characters with letters and numbers';
    final confirmErr =
        _confirmPassCtl.text == _newPassCtl.text ? null : 'Passwords do not match';
    setState(() {
      _otpError = otpErr;
      _newPassError = newErr;
      _confirmError = confirmErr;
    });
    if (otpErr != null || newErr != null || confirmErr != null) return;

    setState(() => _loading = true);
    try {
      await ref.read(authControllerProvider.notifier).resetPassword(
            otp: _otp,
            newPassword: _newPassCtl.text,
          );
      if (!mounted) return;
      _timer?.cancel();
      setState(() {
        _stage = _Stage.credentials;
        _mode = _Mode.signIn;
        _passCtl.clear();
      });
      _toast('Password updated. Please sign in.');
    } catch (error) {
      if (mounted) _toast(error is HisaabAuthException ? error.message : error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---- build ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (_stage) {
      _Stage.credentials => _buildCredentials(context),
      _Stage.verifyEmail => _buildVerifyEmail(context),
      _Stage.resetOtp => _buildResetOtp(context),
    };
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey<_Stage>(_stage), child: page),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: context.ts.labelM),
    );
  }

  Widget _eyeButton(bool obscured, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscured ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        size: 20,
      ),
    );
  }

  Widget _backButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: IconButton(
          onPressed: () {
            _timer?.cancel();
            setState(() => _stage = _Stage.credentials);
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
    );
  }

  Widget _buildCredentials(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final isSignIn = _mode == _Mode.signIn;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: HisaabLogoMark(size: 56, glow: true)),
          const SizedBox(height: 12),
          Text('Hisaab', textAlign: TextAlign.center, style: s.headline),
          const SizedBox(height: 4),
          Text(
            'Apna hisaab, automatically.',
            textAlign: TextAlign.center,
            style: s.bodyM.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: 24),
          _ModeSwitch(
            isSignIn: isSignIn,
            onChanged: (signIn) => setState(() {
              _mode = signIn ? _Mode.signIn : _Mode.signUp;
              _emailError = null;
              _passError = null;
            }),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: OutlinedButton(
              onPressed: _loading ? null : _continueWithGoogle,
              style: OutlinedButton.styleFrom(
                backgroundColor: c.card,
                side: BorderSide(color: c.primary.withValues(alpha: 0.45)),
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.border),
                    ),
                    child: const Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFF4285F5),
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'Continue with Google',
                      overflow: TextOverflow.ellipsis,
                      style: s.labelL.copyWith(color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Divider(color: c.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: s.caption.copyWith(color: c.textMuted)),
              ),
              Expanded(child: Divider(color: c.border)),
            ],
          ),
          const SizedBox(height: 16),
          _fieldLabel(context, 'Email'),
          TextField(
            controller: _emailCtl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            style: s.bodyL,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            decoration: HisaabInput.decoration(
              context,
              hint: 'you@example.com',
              errorText: _emailError,
              prefixIcon: const Icon(Icons.email_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 14),
          _fieldLabel(context, 'Password'),
          TextField(
            controller: _passCtl,
            obscureText: _obscurePass,
            textInputAction: TextInputAction.done,
            style: s.bodyL,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_passError != null) setState(() => _passError = null);
            },
            decoration: HisaabInput.decoration(
              context,
              hint: isSignIn ? 'Your password' : 'At least 8 characters',
              errorText: _passError,
              prefixIcon: const Icon(Icons.lock_rounded, size: 20),
              suffixIcon: _eyeButton(
                _obscurePass,
                () => setState(() => _obscurePass = !_obscurePass),
              ),
            ),
          ),
          if (isSignIn)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _forgotPassword,
                child: const Text('Forgot Password?'),
              ),
            )
          else
            const SizedBox(height: 12),
          const SizedBox(height: 8),
          HisaabPrimaryButton(
            label: isSignIn ? 'Sign In' : 'Create Account',
            loading: _loading,
            onPressed: _submit,
          ),
          TextButton(
            onPressed: _loading ? null : () async {
              setState(() => _loading = true);
              try {
                await ref.read(authControllerProvider.notifier).continueAsGuest();
                if (mounted) widget.onAuthenticated();
              } catch (error) {
                if (mounted) _toast(error.toString());
              } finally {
                if (mounted) setState(() => _loading = false);
              }
            },
            child: const Text('Continue as Guest'),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isSignIn ? 'New to Hisaab?' : 'Already have an account?',
                style: s.bodyM.copyWith(color: c.textMuted),
              ),
              TextButton(
                onPressed: () => setState(
                  () => _mode = isSignIn ? _Mode.signUp : _Mode.signIn,
                ),
                child: Text(isSignIn ? 'Create account' : 'Sign in'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyEmail(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final canResend = _secondsLeft == 0;

    return Column(
      children: [
        _backButton(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 48),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: c.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.mail_rounded, size: 34, color: c.primary),
                ),
                const SizedBox(height: 20),
                Text('Verify your email', style: s.titleL),
                const SizedBox(height: 8),
                Text(
                  'We sent a verification link to',
                  style: s.bodyM.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.chip,
                    borderRadius: BorderRadius.circular(HisaabRadius.chip),
                  ),
                  child: Text(
                    _emailCtl.text.trim().isEmpty
                        ? 'suleman@example.com'
                        : _emailCtl.text.trim(),
                    style: s.labelM,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Tap the link in the email to activate your account. Check Spam if you cannot find it.',
                  textAlign: TextAlign.center,
                  style: s.caption.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            children: [
              HisaabPrimaryButton(
                label: 'Open Email App',
                onPressed: () async {
                  final opened = await ref.read(authControllerProvider.notifier).openMailApp(_emailCtl.text);
                  if (mounted && !opened) _toast('Open your mail app and tap the verification link.');
                },
              ),
              const SizedBox(height: 10),
              HisaabSecondaryButton(
                onPressed: canResend ? _resendLink : null,
                label: Text.rich(
                  TextSpan(
                    text: canResend ? 'Resend link' : 'Resend link in ',
                    children: [
                      if (!canResend)
                        TextSpan(
                          text: _formatSeconds(_secondsLeft),
                          style: s.labelL.copyWith(color: c.primary),
                        ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      _timer?.cancel();
                      setState(() => _stage = _Stage.credentials);
                    },
                    child: const Text('Use a different email'),
                  ),
                  TextButton(
                    onPressed: () {
                      // Verification is completed by the user's email provider.
                      ref.read(authControllerProvider.notifier).markEmailVerified().then((_) {
                        if (mounted) widget.onAuthenticated();
                      }).catchError((Object error) {
                        if (mounted) _toast(error.toString());
                      });
                    },
                    child: const Text("I've verified my email"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResetOtp(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final canResend = _secondsLeft == 0;
    final strength = _strength(_newPassCtl.text);

    final strengthColors = <Color>[c.critical, c.critical, c.warning, c.income, c.income];
    final strengthLabels = <String>[
      'Too short',
      'Weak password',
      'Fair password',
      'Good password',
      'Strong password',
    ];
    final meterColor = strengthColors[strength];

    return Column(
      children: [
        _backButton(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reset your password', style: s.headline),
                const SizedBox(height: 6),
                Text(
                  'Enter the 6-digit code we emailed to $_maskedEmail',
                  style: s.bodyM.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: 20),
                _OtpInput(
                  hasError: _otpError != null,
                  onChanged: (value) => setState(() {
                    _otp = value;
                    _otpError = null;
                  }),
                ),
                if (_otpError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _otpError!,
                      style: s.caption.copyWith(color: c.critical),
                    ),
                  ),
                const SizedBox(height: 12),
                Center(
                  child: canResend
                      ? TextButton(
                          onPressed: _resendOtp,
                          child: const Text('Resend code'),
                        )
                      : Text.rich(
                          TextSpan(
                            text: "Didn't get it?  ",
                            style: s.caption.copyWith(color: c.textMuted),
                            children: [
                              TextSpan(
                                text: 'Resend in ${_formatSeconds(_secondsLeft)}',
                                style: s.labelM.copyWith(
                                  fontSize: 12,
                                  color: c.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                _fieldLabel(context, 'New password'),
                TextField(
                  controller: _newPassCtl,
                  obscureText: _obscureNew,
                  style: s.bodyL,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() => _newPassError = null),
                  decoration: HisaabInput.decoration(
                    context,
                    hint: 'At least 8 characters',
                    errorText: _newPassError,
                    prefixIcon: const Icon(Icons.lock_rounded, size: 20),
                    suffixIcon: _eyeButton(
                      _obscureNew,
                      () => setState(() => _obscureNew = !_obscureNew),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i < strength ? meterColor : c.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      if (i < 3) const SizedBox(width: 6),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  strengthLabels[strength],
                  style: s.caption.copyWith(color: meterColor),
                ),
                const SizedBox(height: 14),
                _fieldLabel(context, 'Confirm new password'),
                TextField(
                  controller: _confirmPassCtl,
                  obscureText: _obscureConfirm,
                  style: s.bodyL,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() => _confirmError = null),
                  onSubmitted: (_) => _resetPassword(),
                  decoration: HisaabInput.decoration(
                    context,
                    hint: 'Re-enter the new password',
                    errorText: _confirmError,
                    prefixIcon: const Icon(Icons.lock_rounded, size: 20),
                    suffixIcon: _eyeButton(
                      _obscureConfirm,
                      () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: HisaabPrimaryButton(
            label: 'Reset Password',
            loading: _loading,
            onPressed: _resetPassword,
          ),
        ),
      ],
    );
  }
}

/// Sign In / Sign Up segmented control.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.isSignIn, required this.onChanged});

  final bool isSignIn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;

    Widget segment(String label, bool selected, bool signInValue) {
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(signInValue),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? c.card : Colors.transparent,
              borderRadius: BorderRadius.circular(HisaabRadius.small),
              boxShadow: selected
                  ? HisaabShadows.card(Theme.of(context).brightness)
                  : const [],
            ),
            child: Text(
              label,
              style: s.labelM.copyWith(color: selected ? c.text : c.textMuted),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.chip,
        borderRadius: BorderRadius.circular(HisaabRadius.input),
      ),
      child: Row(
        children: [
          segment('Sign In', isSignIn, true),
          segment('Sign Up', !isSignIn, false),
        ],
      ),
    );
  }
}

/// Six-box one-time-code input backed by a single invisible text field, so
/// paste, SMS autofill and backspace all work naturally.
class _OtpInput extends StatefulWidget {
  const _OtpInput({required this.onChanged, this.hasError = false});

  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  State<_OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<_OtpInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    _focus.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _focus.removeListener(_refresh);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits != value) {
      _controller.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
    widget.onChanged(digits);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final text = _controller.text;

    return SizedBox(
      height: 58,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < 6; i++) ...[
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final filled = i < text.length;
                      final active = _focus.hasFocus && i == text.length;
                      final borderColor = widget.hasError
                          ? c.critical
                          : (active ? c.primary : c.border);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(HisaabRadius.input),
                          border: Border.all(
                            color: borderColor,
                            width: active ? 1.5 : 1,
                          ),
                        ),
                        child: Text(filled ? text[i] : '', style: s.titleL),
                      );
                    },
                  ),
                ),
                if (i < 5) const SizedBox(width: 8),
              ],
            ],
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                maxLength: 6,
                keyboardType: TextInputType.number,
                showCursor: false,
                enableInteractiveSelection: false,
                onChanged: _handleChanged,
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
          ),
        ],
      ),
    );
  }
}