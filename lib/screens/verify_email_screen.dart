import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/start_flow.dart';
import '../styles.dart';

enum _SendStatus { sending, sent, failed }

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  int _secondsLeft = 0;
  _SendStatus _status = _SendStatus.sent;
  bool _isSending = false;
  bool _isChecking = false;

  String get _email => AuthService.currentUser?.email ?? '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (AuthService.verificationEverSent) {
      _status = _SendStatus.sent;
      _startCooldown(AuthService.verificationSecondsLeft);
    } else {
      _status = _SendStatus.sending;
      WidgetsBinding.instance.addPostFrameCallback((_) => _send());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkVerified(silent: true);
    }
  }

  void _startCooldown(int seconds) {
    _timer?.cancel();
    _secondsLeft = seconds;

    if (seconds <= 0) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() => _secondsLeft--);

      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _send() async {
    if (_isSending) return;

    setState(() {
      _isSending = true;
      _status = _SendStatus.sending;
    });

    try {
      await AuthService.sendEmailVerification();
      if (!mounted) return;

      setState(() {
        _status = _SendStatus.sent;
        _startCooldown(AuthService.verificationCooldownSeconds);
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _status = _SendStatus.failed);

      final message = AuthService.messageFor(e);
      if (message != null) _showMessage(message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = _SendStatus.failed);
      _showMessage('Não foi possível enviar o e-mail. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _checkVerified({bool silent = false}) async {
    if (_isChecking) return;

    setState(() => _isChecking = true);

    try {
      final verified = await AuthService.reloadAndCheckVerified();
      if (!mounted) return;

      if (verified) {
        await StartFlow.go(context);
      } else if (!silent) {
        _showMessage(
          'Ainda não encontramos a confirmação. Abra o link que enviamos por e-mail.',
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!silent) {
        final message = AuthService.messageFor(e);
        if (message != null) _showMessage(message);
      }
    } catch (_) {
      if (!silent) {
        _showMessage('Não foi possível verificar agora. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  String get _introText {
    switch (_status) {
      case _SendStatus.sending:
        return "Enviando o link de confirmação para\n";
      case _SendStatus.sent:
        return "Enviamos um link de confirmação para\n";
      case _SendStatus.failed:
        return "Não conseguimos enviar o link para\n";
    }
  }

  String get _resendLabel {
    if (_isSending) return "Enviando...";
    if (_secondsLeft > 0) return "Reenviar e-mail em ${_secondsLeft}s";
    if (_status == _SendStatus.failed) return "Tentar enviar de novo";
    return "Reenviar e-mail";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16, top: 8),
                  child: TextButton(
                    onPressed: AuthService.signOut,
                    child: Text(
                      "Sair",
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _buildIcon(),
              const SizedBox(height: 32),
              Text(
                "Confirme seu\ne-mail",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(
                    style: GoogleFonts.poppins(
                      color: Styles.graySecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w300,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(text: _introText),
                      TextSpan(
                        text: _email,
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Não encontrou? Confira também a caixa de spam.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Styles.grayDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 48),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildConfirmedButton(),
              ),
              const SizedBox(height: 8),
              _buildResend(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Styles.bgGray,
        border: Border.all(color: Styles.purplePrimary, width: 1.5),
      ),
      child: const Icon(
        Icons.mark_email_unread_outlined,
        size: 40,
        color: Styles.purpleLight,
      ),
    );
  }

  Widget _buildConfirmedButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Styles.purplePrimary, Styles.purpleSecondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isChecking ? null : _checkVerified,
          child: Center(
            child: _isChecking
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    "Já confirmei",
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildResend() {
    final canResend = _secondsLeft <= 0 && !_isSending;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canResend ? _send : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Text(
          _resendLabel,
          style: GoogleFonts.poppins(
            color: canResend ? Styles.purplePrimary : Styles.grayDark,
            fontSize: 12,
            fontWeight: FontWeight.w300,
            decoration:
                canResend ? TextDecoration.underline : TextDecoration.none,
            decorationColor: Styles.purplePrimary,
          ),
        ),
      ),
    );
  }
}