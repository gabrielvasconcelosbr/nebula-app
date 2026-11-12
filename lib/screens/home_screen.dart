import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import '../widgets/achievement_celebration.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/user_avatar.dart';
import '../services/profile_store.dart';
import 'current_trail_screen.dart';
import 'daily_blocks_screen.dart';
import 'soft_skills_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AchievementCelebration.showIfAny(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(),
              const SizedBox(height: 24),
              _buildGreeting(),
              const SizedBox(height: 24),
              Divider(
                color: Styles.grayDark.withValues(alpha: 0.2),
                thickness: 1,
                height: 1,
              ),
              const SizedBox(height: 24),
              _buildSearchField(),
              const SizedBox(height: 20),
              _buildNavCard(
                title: "Blocos do Dia",
                fontSize: 24,
                subtitle: "Conteúdos recomendados para hoje",
                colors: [Styles.purplePrimary, Styles.purpleLight],
                imagePath: './assets/img/puzzle-icon.png',
                imageScale: 1.6,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DailyBlocksScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildNavCard(
                title: "Trilha Atual",
                fontSize: 24,
                subtitle: "Continue seu percurso de aprendizagem",
                colors: [Styles.purpleDark, Styles.purpleDark2],
                imagePath: './assets/img/trekking-icon.png',
                imageScale: 0.9,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CurrentTrailScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildNavCard(
                title: "Soft Skills",
                fontSize: 24,
                subtitle: "Desenvolva competências essenciais",
                colors: const [Color(0xFFF5A623), Color(0xFFE8823C)],
                imagePath: './assets/img/brain-icon.png',
                imageScale: 1.05,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SoftSkillsScreen()),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }

  void _openProfile() {
    navigateToTab(context, 3);
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: _openProfile,
          child: const CurrentUserAvatar(size: 40),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ListenableBuilder(
            listenable: ProfileStore.instance,
            builder: (context, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Olá, ${ProfileStore.instance.firstName}!",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _openProfile,
                    child: Text(
                      "Ver perfil",
                      style: GoogleFonts.poppins(
                        color: Styles.grayDark,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Text(
      "O que você vai\nestudar hoje?",
      style: GoogleFonts.poppins(
        color: Styles.whitePrimary,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Styles.bgGray,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        readOnly: true,
        onTap: () => navigateToTab(context, 1),
        style: GoogleFonts.poppins(color: Styles.whitePrimary, fontSize: 13),
          decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Styles.grayDark, size: 20),
          hintText: "Busque seus cursos e trilhas",
          hintStyle: GoogleFonts.poppins(color: Styles.grayDark, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildNavCard({
    required String title,
    required String subtitle,
    required int fontSize,
    required List<Color> colors,
    required String imagePath,
    required VoidCallback onTap,
    double imageScale = 1.0,
  }) {
    return Container(
      width: double.infinity,
      height: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: Center(
                  child: Opacity(
                    opacity: 1,
                    child: Transform.scale(
                      scale: imageScale,
                      child: Image.asset(
                        imagePath,
                        height: 130,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.auto_awesome_outlined,
                          size: 110,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: fontSize.toDouble(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
