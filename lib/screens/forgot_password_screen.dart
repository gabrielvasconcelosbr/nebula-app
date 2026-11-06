import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import 'password_reset_sent_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final TextEditingController _emailController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _goToSent(String email) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PasswordResetSentScreen(email: email),
      ),
    );
  }

  Future<void> _handleSend() async {
    final email = _emailController.text.trim();

    if (!_emailPattern.hasMatch(email)) {
      _showMessage('Informe um e-mail válido.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.sendPasswordReset(email);
      if (!mounted) return;
      _goToSent(email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        if (!mounted) return;
        _goToSent(email);
      } else {
        final message = AuthService.messageFor(e);
        if (message != null) _showMessage(message);
      }
    } catch (_) {
      _showMessage('Algo deu errado. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
              const SizedBox(height: 56),
              Text(
                "Esqueci a senha",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Digite seu e-mail e enviaremos um link para você criar uma nova senha.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildEmailField(),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildSubmitButton(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextField(
      controller: _emailController,
      autofocus: widget.initialEmail.isEmpty,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleSend(),
      style: GoogleFonts.poppins(color: Styles.whitePrimary, fontSize: 13),
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.alternate_email,
          color: Styles.grayDark,
          size: 20,
        ),
        hintText: "Digite seu e-mail",
        hintStyle: GoogleFonts.poppins(color: Styles.grayDark, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        isDense: true,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Styles.grayDark),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Styles.purplePrimary),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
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
          onTap: _isLoading ? null : _handleSend,
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    "Enviar link",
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
}