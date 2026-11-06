import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../styles.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/profile_header.dart';
import 'about_screen.dart';
import 'delete_account_screen.dart';
import 'profile_setup_screen.dart';
import 'support_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  static const Color _danger = Color(0xFFE57373);

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Em breve.')),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Styles.bgGray,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Sair da conta?',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          content: Text(
            'Você precisará entrar de novo para acessar seu perfil.',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancelar',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Sair',
                style: GoogleFonts.poppins(
                  color: Styles.purpleLight,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await AuthService.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: ProfileTopBar(onBack: () => Navigator.pop(context)),
              ),
              const SizedBox(height: 40),
              const ProfileHeader(),
              const SizedBox(height: 20),
              _buildOption(
                'Editar perfil',
                () => _open(context, ProfileSetupScreen(isEditing: true)),
              ),
              _buildOption('Pagamento', () => _showComingSoon(context)),
              _buildOption('Suporte', () => _open(context, SupportScreen())),
              _buildOption(
                'Sobre o App',
                () => _open(context, AboutScreen()),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 140,
                height: 34,
                child: OutlinedButton(
                  onPressed: () => _confirmSignOut(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Styles.whitePrimary, width: 1),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    'Sair',
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _open(context, DeleteAccountScreen()),
                child: Text(
                  'Excluir conta',
                  style: GoogleFonts.poppins(
                    color: _danger,
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Styles.whitePrimary,
              size: 26,
            ),
          ],
        ),
      ),
    );
  }
}