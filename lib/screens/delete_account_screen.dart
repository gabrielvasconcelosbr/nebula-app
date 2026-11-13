import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/achievement_service.dart';
import '../services/auth_service.dart';
import '../services/notes_store.dart';
import '../services/profile_store.dart';
import '../services/daily_blocks_store.dart';
import '../services/quiz_storage.dart';
import '../services/resume_profile_storage.dart';
import '../services/soft_skill_store.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  static const Color _danger = Color(0xFFE57373);

  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isDeleting = false;

  bool get _usesPassword => AuthService.usesPassword;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _handleDelete() async {
    if (_isDeleting) return;

    if (_usesPassword && _passwordController.text.isEmpty) {
      _showMessage('Digite sua senha para confirmar.');
      return;
    }

    final uid = AuthService.uid;
    if (uid == null) return;

    setState(() => _isDeleting = true);

    try {
      if (_usesPassword) {
        await AuthService.reauthenticateWithPassword(_passwordController.text);
      } else {
        await AuthService.reauthenticateWithGoogle();
      }

      await AuthService.deleteAccount();
      await ProfileStore.instance.deleteLocalData(uid);
      await QuizStorage.clearFor(uid);
      await ResumeProfileStorage.clearFor(uid);
      await NotesStore.instance.deleteLocalData(uid);
      await AchievementService.clearFor(uid);
      await TrailProgressStore.instance.deleteLocalData(uid);
      await SoftSkillStore.instance.deleteLocalData(uid);
      await DailyBlocksStore.instance.deleteLocalData(uid);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        _showMessage('Senha incorreta.');
      } else {
        final message = AuthService.messageFor(e);
        if (message != null) _showMessage(message);
      }
    } catch (_) {
      _showMessage('Não foi possível excluir a conta. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isDeleting = false);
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
                    onPressed: _isDeleting ? null : () => Navigator.pop(context),
                    icon: const BackIcon(size: 20),
                    color: Styles.whitePrimary,
                    tooltip: 'Voltar',
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Styles.bgGray,
                  border: Border.all(color: _danger, width: 1.5),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  size: 40,
                  color: _danger,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                "Excluir conta",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Essa ação é permanente. Vamos apagar sua conta, seu nome e os dados guardados neste aparelho, como foto e respostas do quiz. Não dá para desfazer.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _usesPassword
                    ? _buildPasswordField()
                    : Text(
                        "Para confirmar, vamos pedir que você entre com o Google de novo.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Styles.graySecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildDeleteButton(),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isDeleting ? null : () => Navigator.pop(context),
                child: Text(
                  "Cancelar",
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleDelete(),
      style: GoogleFonts.poppins(color: Styles.whitePrimary, fontSize: 13),
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.lock_outline,
          color: Styles.grayDark,
          size: 20,
        ),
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
        hintText: "Digite sua senha para confirmar",
        hintStyle: GoogleFonts.poppins(color: Styles.grayDark, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        isDense: true,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Styles.grayDark),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: _danger),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _danger, width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isDeleting ? null : _handleDelete,
          child: Center(
            child: _isDeleting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _danger,
                    ),
                  )
                : Text(
                    "Excluir minha conta",
                    style: GoogleFonts.poppins(
                      color: _danger,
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
