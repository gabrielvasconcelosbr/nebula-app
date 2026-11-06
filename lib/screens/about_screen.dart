import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import 'privacy_policy_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
              Image.asset(
                'assets/img/nebula-icon.png',
                width: 72,
                height: 72,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.blur_on,
                  size: 72,
                  color: Styles.purplePrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "NEBULA",
                style: GoogleFonts.unbounded(
                  color: Styles.whitePrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Estude no ritmo do seu tempo",
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 48),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Política de Privacidade',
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}