import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../styles.dart';
import '../services/start_flow.dart';
import '../utils/validators.dart';
import './privacy_policy_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _obscurePassword = true;
  bool _acceptedPolicy = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _goNext() => StartFlow.go(context);

  Future<void> _handleSignUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showMessage('Preencha e-mail, senha e confirmação.');
      return;
    }

    if (!Validators.isValidEmail(email)) {
      _showMessage('Informe um e-mail válido.');
      return;
    }

    final passwordError = Validators.passwordError(password);
    if (passwordError != null) {
      _showMessage(passwordError);
      return;
    }

    if (password != confirm) {
      _showMessage('As senhas não coincidem.');
      return;
    }

    if (!_acceptedPolicy) {
      _showMessage('Aceite a Política de Privacidade para continuar.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.signUpWithEmail(email: email, password: password);
      if (!mounted) return;
      TextInput.finishAutofillContext();
      _goNext();
    } on FirebaseAuthException catch (e) {
      final message = AuthService.messageFor(e);
      if (message != null) _showMessage(message);
    } catch (_) {
      _showMessage('Algo deu errado. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignUp() async {
    if (!_acceptedPolicy) {
      _showMessage('Aceite a Política de Privacidade para continuar.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.signInWithGoogle();
      if (!mounted) return;
      _goNext();
    } on FirebaseAuthException catch (e) {
      final message = AuthService.messageFor(e);
      if (message != null) _showMessage(message);
    } catch (_) {
      _showMessage('Não foi possível entrar com o Google.');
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
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              Row(
                children: [
                  Image.asset(
                    'assets/img/nebula-icon.png',
                    width: 32,
                    height: 32,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "NEBULA",
                    style: GoogleFonts.unbounded(
                      color: Styles.whitePrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 100),

              Center(
                child: Text(
                  "Cadastro",
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTextField(
                      controller: _emailController,
                      icon: Icons.alternate_email,
                      hint: "Digite seu e-mail",
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      onSubmitted: (_) => _passwordFocus.requestFocus(),
                    ),
                    const SizedBox(height: 24),
                    _buildTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      icon: Icons.lock_outline,
                      hint: "Digite sua senha",
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      onSubmitted: (_) => _confirmFocus.requestFocus(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: Styles.graySecondary,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        "Mínimo de ${Validators.minPasswordLength} caracteres",
                        style: GoogleFonts.poppins(
                          color: Styles.grayDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildTextField(
                      controller: _confirmController,
                      focusNode: _confirmFocus,
                      icon: Icons.lock_outline,
                      hint: "Confirme sua senha",
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      onSubmitted: (_) => _handleSignUp(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _buildConsent(),

              const SizedBox(height: 24),

              Container(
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
                    onTap: _isLoading ? null : _handleSignUp,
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
                              "Criar conta",
                              style: GoogleFonts.poppins(
                                color: Styles.whitePrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  "ou",
                  style: GoogleFonts.poppins(
                    color: Styles.grayDark,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF232323),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isLoading ? null : _handleGoogleSignUp,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/img/google-icon.png',
                          width: 18,
                          height: 18,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.circle, size: 18, color: Colors.white24),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Entrar com Google",
                          style: GoogleFonts.poppins(
                            color: Styles.whitePrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConsent() {
    final style = GoogleFonts.poppins(
      color: Styles.graySecondary,
      fontSize: 12,
      fontWeight: FontWeight.w300,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _acceptedPolicy = !_acceptedPolicy),
          child: Padding(
            padding: const EdgeInsets.only(top: 1, right: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _acceptedPolicy ? Styles.purplePrimary : Styles.grayDark,
                  width: 1.5,
                ),
                gradient: _acceptedPolicy
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Styles.purpleLight, Styles.purplePrimary],
                      )
                    : null,
              ),
              child: _acceptedPolicy
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
          ),
        ),
        Expanded(
          child: Wrap(
            children: [
              Text("Li e aceito a ", style: style),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
                child: Text(
                  "Política de Privacidade",
                  style: style.copyWith(
                    color: Styles.purplePrimary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool obscureText = false,
    Widget? suffixIcon,
    FocusNode? focusNode,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      enableSuggestions: !obscureText,
      autocorrect: !obscureText,
      onSubmitted: onSubmitted,
      style: GoogleFonts.poppins(color: Styles.whitePrimary, fontSize: 13),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Styles.grayDark, size: 20),
        suffixIcon: suffixIcon,
        hintText: hint,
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
}