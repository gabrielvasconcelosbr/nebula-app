import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../screens/resume_upload_screen.dart';
import '../screens/verify_email_screen.dart';
import 'auth_service.dart';
import 'profile_store.dart';
import 'quiz_storage.dart';
import 'resume_profile_storage.dart';
import 'package:flutter/foundation.dart';
import 'trail_progress_store.dart';

/// ATALHO DE DESENVOLVIMENTO: true = abre direto na tela de upload do currículo.
/// Só funciona em modo debug. LEMBRAR DE COLOCAR PRA FALSE EM TODO COMMIT!!!!!!!!!.
const bool debugForceResumeFlow = false;

/// ATALHO DE DESENVOLVIMENTO: true = junto com o atalho acima, apaga o
/// progresso das trilhas da conta logada. LEMBRAR DE COLOCAR PRA FALSE EM TODO COMMIT!!!!!!!!!.
const bool debugResetTrailProgress = false;

class StartFlow {
  static bool _debugShortcutUsed = false;
  static Future<Widget> nextScreen() async {
    if (AuthService.currentUser == null) {
      return const LoginScreen();
    }

    if (AuthService.needsEmailVerification) {
      return const VerifyEmailScreen();
    }

    if (kDebugMode && debugForceResumeFlow && !_debugShortcutUsed) {
      _debugShortcutUsed = true;

      final uid = AuthService.currentUser?.uid;
      if (debugResetTrailProgress && uid != null) {
        await TrailProgressStore.instance.deleteLocalData(uid);
      }
      return const ResumeUploadScreen();
    }

    if (!await ProfileStore.instance.isSetupDone()) {
      return const ProfileSetupScreen();
    }

    final personalized =
        await QuizStorage.hasResult() || await ResumeProfileStorage.hasProfile();

    if (!personalized) {
      return const ResumeUploadScreen();
    }

    return const HomeScreen();
  }

  static Future<void> go(BuildContext context) async {
    final screen = await nextScreen();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => screen),
      (route) => false,
    );
  }
}
