import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  static String? get displayName => _auth.currentUser?.displayName;

  static const bool requireEmailVerification = true;

  static const int verificationCooldownSeconds = 30;

  static DateTime? _lastVerificationSentAt;

  static bool get verificationEverSent => _lastVerificationSentAt != null;

  static int get verificationSecondsLeft {
    final sentAt = _lastVerificationSentAt;
    if (sentAt == null) return 0;

    final elapsed = DateTime.now().difference(sentAt).inSeconds;
    return (verificationCooldownSeconds - elapsed)
        .clamp(0, verificationCooldownSeconds)
        .toInt();
  }

  static String? get uid => _auth.currentUser?.uid;

  static bool get usesPassword {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.providerData.any((info) => info.providerId == 'password');
  }

  static bool get needsEmailVerification {
    final user = _auth.currentUser;
    if (user == null) return false;
    return requireEmailVerification && usesPassword && !user.emailVerified;
  }

  static String fullNameFrom(String? displayName, String? email) {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name.split(RegExp(r'\s+')).join(' ');

    if (email != null && email.contains('@')) return email.split('@').first;

    return 'Estudante';
  }

  static String firstNameFrom(String? displayName, String? email) {
    return fullNameFrom(displayName, email).split(' ').first;
  }

  static String get firstName {
    final user = _auth.currentUser;

    return firstNameFrom(user?.displayName, user?.email);
  }

  static String get fullName {
    final user = _auth.currentUser;

    return fullNameFrom(user?.displayName, user?.email);
  }

  static Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  static Future<User?> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user != null && name != null && name.trim().isNotEmpty) {
      await user.updateDisplayName(name.trim());
    }

    if (user != null && requireEmailVerification) {
      try {
        await sendEmailVerification();
      } catch (_) {}
    }

    return user;
  }

  static Future<User?> signInWithGoogle() async {
    final credential = await _auth.signInWithProvider(GoogleAuthProvider());
    return credential.user;
  }

  static Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await user.updateDisplayName(name.trim());
    await user.reload();
  }

  static Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  static Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
    _lastVerificationSentAt = DateTime.now();
  }

  static Future<bool> reloadAndCheckVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  static Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) return;

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  static Future<void> reauthenticateWithGoogle() async {
    await _auth.currentUser?.reauthenticateWithProvider(GoogleAuthProvider());
  }

  static Future<void> deleteAccount() async {
    await _auth.currentUser?.delete();
  }

  static Future<String?> getIdToken({bool forceRefresh = false}) async {
    return _auth.currentUser?.getIdToken(forceRefresh);
  }

  static Future<void> signOut() async {
    _lastVerificationSentAt = null;
    await _auth.signOut();
  }

  static String? messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-disabled':
        return 'Esta conta foi desativada.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha precisa ter pelo menos 6 caracteres.';
      case 'network-request-failed':
        return 'Sem conexão. Verifique sua internet.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente de novo.';
      case 'account-exists-with-different-credential':
        return 'Já existe uma conta com este e-mail usando outro método de login.';
      case 'requires-recent-login':
        return 'Por segurança, entre novamente para continuar.';
      case 'canceled':
      case 'web-context-canceled':
        return null;
      default:
        return 'Não foi possível concluir. Tente novamente.';
    }
  }
}