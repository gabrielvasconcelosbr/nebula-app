import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';

class PasswordResetSentScreen extends StatefulWidget {
  final String email;
  final String backLabel;
  final bool popToRoot;

  const PasswordResetSentScreen({
    super.key,
    required this.email,
    this.backLabel = 'Voltar ao login',
    this.popToRoot = true,
  });

  @override
  State<PasswordResetSentScreen> createState() =>
      _PasswordResetSentScreenState();
}

class _PasswordResetSentScreenState extends State<PasswordResetSentScreen> {
  static const int _cooldownSeconds = 30;

  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    _secondsLeft = _cooldownSeconds;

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

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _isResending) return;

    setState(() => _isResending = true);

    try {
      await AuthService.sendPasswordReset(widget.email);
      if (!mounted) return;
      setState(_startCooldown);
      _showMessage('E-mail reenviado.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        if (!mounted) return;
        setState(_startCooldown);
        _showMessage('E-mail reenviado.');
      } else {
        final message = AuthService.messageFor(e);
        if (message != null) _showMessage(message);
      }
    } catch (_) {
      _showMessage('Não foi possível reenviar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const BackIcon(size: 20),
                    color: Styles.whitePrimary,
                    tooltip: 'Voltar',
                  ),
                ),
              ),
              const SizedBox(height: 40),
              _buildIcon(),
              const SizedBox(height: 32),
              Text(
                "Verifique seu\ne-mail",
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
                      const TextSpan(
                        text: "Enviamos um link para redefinir sua senha em\n",
                      ),
                      TextSpan(
                        text: widget.email,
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
                child: _buildBackToLoginButton(),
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
        Icons.mark_email_read_outlined,
        size: 40,
        color: Styles.purpleLight,
      ),
    );
  }

  Widget _buildBackToLoginButton() {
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
          onTap: () {
            if (widget.popToRoot) {
              Navigator.popUntil(context, (route) => route.isFirst);
            } else {
              Navigator.pop(context);
            }
          },
          child: Center(
            child: Text(
              widget.backLabel,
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
    final canResend = _secondsLeft <= 0 && !_isResending;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canResend ? _resend : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Text(
          _secondsLeft > 0
              ? "Reenviar e-mail em ${_secondsLeft}s"
              : "Reenviar e-mail",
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