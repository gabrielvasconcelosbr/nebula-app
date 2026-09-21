import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
              _buildGreetingAndPanel(),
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
                onTap: () {},
              ),
              const SizedBox(height: 16),
              _buildNavCard(
                title: "Trilha Atual",
                fontSize: 24,
                subtitle: "Continue seu percurso de aprendizagem",
                colors: [Styles.purpleDark, Styles.purpleDark2],
                imagePath: './assets/img/trekking-icon.png',
                onTap: () {},
              ),
              const SizedBox(height: 16),
              _buildNavCard(
                title: "Soft Skills",
                fontSize: 24,
                subtitle: "Desenvolva competências essenciais",
                colors: const [Color(0xFFF5A623), Color(0xFFE8823C)],
                imagePath: './assets/img/brain-icon.png',
                onTap: () {},
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Styles.grayDark,
          backgroundImage: const AssetImage('./assets/img/icon-placeholder.png'),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Olá, David!",
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              "Ver perfil",
              style: GoogleFonts.poppins(
                color: Styles.grayDark,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreetingAndPanel() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            "O que você vai estudar hoje?",
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Transform.translate(
          offset: const Offset(0, -60),
          child: Container(
            width: 140,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Styles.bgGray,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Styles.purplePrimary,
                width: 0.6,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Painel Diário",
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "Resumo do seu dia",
                  style: GoogleFonts.poppins(
                    color: Styles.grayDark,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: const LinearGradient(
                      colors: [Styles.purplePrimary, Styles.purpleLight],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        "30min",
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(Icons.access_time, color: Styles.whitePrimary, size: 16),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        "Motivado",
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(Icons.emoji_emotions_outlined, color: Styles.whitePrimary, size: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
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
                    child: Image.asset(
                      imagePath,
                      height: 130,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.auto_awesome_outlined,
                        size: 110,
                        color: Colors.white.withOpacity(0.8),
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

  Widget _buildBottomNavBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
          decoration: BoxDecoration(
          color: Styles.bgGray,
          borderRadius: BorderRadius.circular(32),
        ),
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavIcon(Icons.home, isActive: true),
            _buildNavIcon(Icons.search, isActive: false),
            _buildNavIcon(Icons.hexagon_outlined, isActive: false),
            _buildNavIcon(Icons.person_outline, isActive: false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, {required bool isActive}) {
    return Icon(
      icon,
      color: isActive ? Styles.whitePrimary : Styles.grayDark,
      size: 24,
    );
  }
}