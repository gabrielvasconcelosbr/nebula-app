import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../styles.dart';
import '../services/start_flow.dart';
import './forgot_password_screen.dart';
import './privacy_policy_screen.dart';
import './sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _goNext() => StartFlow.go(context);

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Preencha e-mail e senha.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.signInWithEmail(email: email, password: password);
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

  Future<void> _handleGoogleLogin() async {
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

  void _openForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ForgotPasswordScreen(
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );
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
                  "Entrar",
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
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _handleLogin(),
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
                  ],
                ),
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading ? null : _openForgotPassword,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    "Esqueci a senha",
                    style: GoogleFonts.poppins(
                      color: Styles.grayDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),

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
                    onTap: _isLoading ? null : _handleLogin,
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
                              "Acessar",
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
                    onTap: _isLoading ? null : _handleGoogleLogin,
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

              Center(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      color: Styles.grayDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                    children: [
                      const TextSpan(text: "Ainda não possui uma conta? "),
                      TextSpan(
                        text: "Cadastre-se",
                        style: const TextStyle(
                          color: Styles.purplePrimary,
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignUpScreen(),
                              ),
                            );
                          },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildPrivacyNotice(),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyNotice() {
    final style = GoogleFonts.poppins(
      color: Styles.grayDark,
      fontSize: 11,
      fontWeight: FontWeight.w300,
    );

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          Text("Ao continuar, você concorda com a ", style: style),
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
          Text(".", style: style),
        ],
      ),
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