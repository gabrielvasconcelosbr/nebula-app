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

class StartFlow {
  static Future<Widget> nextScreen() async {
    if (AuthService.currentUser == null) {
      return const LoginScreen();
    }

    if (AuthService.needsEmailVerification) {
      return const VerifyEmailScreen();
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
