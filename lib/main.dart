import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import './screens/login_screen.dart';
import './screens/splash_screen.dart';
import './services/daily_blocks_store.dart';
import './services/notes_store.dart';
import './services/profile_store.dart';
import './services/soft_skill_store.dart';
import './services/trail_progress_store.dart';
import 'package:pdfrx/pdfrx.dart';
import './services/gemini_resume_analysis_service.dart';
import './services/resume_analysis_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    const licenses = {
      'Poppins': 'assets/google_fonts/OFL-Poppins.txt',
      'Unbounded': 'assets/google_fonts/OFL-Unbounded.txt',
    };

    for (final entry in licenses.entries) {
      final text = await rootBundle.loadString(entry.value);
      yield LicenseEntryWithLineBreaks([entry.key], text);
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  await pdfrxFlutterInitialize();
  await Firebase.initializeApp();
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
  );
  ResumeAnalysisService.instance = const GeminiResumeAnalysisService();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<User?>? _authSubscription;
  bool _wasSignedIn = false;

  @override
  void initState() {
    super.initState();
    _wasSignedIn = FirebaseAuth.instance.currentUser != null;
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      _onAuthChanged,
    );
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _onAuthChanged(User? user) {
    final signedIn = user != null;

    if (_wasSignedIn && !signedIn) {
      ProfileStore.instance.reset();
      NotesStore.instance.reset();
      TrailProgressStore.instance.reset();
      SoftSkillStore.instance.reset();
      DailyBlocksStore.instance.reset();
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }

    _wasSignedIn = signedIn;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(navigatorKey: navigatorKey, home: const SplashScreen());
  }
}
