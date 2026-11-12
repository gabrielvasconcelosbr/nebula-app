import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/soft_skills_data.dart';
import '../models/soft_skill.dart';
import '../services/soft_skill_store.dart';
import '../styles.dart';
import '../widgets/soft_skill_video_card.dart';
import '../widgets/soft_skills_top_bar.dart';
import 'soft_skill_course_screen.dart';

class SoftSkillsScreen extends StatefulWidget {
  const SoftSkillsScreen({super.key});

  @override
  State<SoftSkillsScreen> createState() => _SoftSkillsScreenState();
}

class _SoftSkillsScreenState extends State<SoftSkillsScreen> {
  static const Color _lineColor = Color(0xFF3C3C3C);
  static const Color _heartRed = Color(0xFFD62F4A);
  static const Color _badgeColor = Color(0xFF0D0D17);

  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    SoftSkillStore.instance.ensureLoaded();
  }

  void _openCourse(SoftSkill item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SoftSkillCourseScreen(skill: item)),
    );
  }

  void _toggleFavorite(SoftSkill item) {
    HapticFeedback.lightImpact();
    SoftSkillStore.instance.toggleFavorite(item.id);
  }

  void _toggleFavoritesFilter() {
    HapticFeedback.selectionClick();
    setState(() => _onlyFavorites = !_onlyFavorites);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 36),
              const SoftSkillsTopBar(title: 'Soft Skills e Carreira'),
              const SizedBox(height: 39),
              _buildHeading('Recomendados', trailing: _buildFavoritesFilter()),
              const SizedBox(height: 42),
              _buildFeaturedSection(),
              ListenableBuilder(
                listenable: SoftSkillStore.instance,
                builder: (context, child) => _buildProgressSections(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSections() {
    final store = SoftSkillStore.instance;
    final inProgress = store.inProgress(softSkills);
    final completed = store.completed(softSkills);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 41),
        _buildHeading('Em Andamento'),
        const SizedBox(height: 14),
        if (inProgress.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 31, vertical: 12),
            child: Text(
              'Você ainda não começou nenhum curso. Toque em um card de Recomendados para começar.',
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 14,
                fontWeight: FontWeight.w300,
                height: 1.5,
              ),
            ),
          )
        else
          for (int i = 0; i < inProgress.length; i++) ...[
            if (i > 0) const SizedBox(height: 36),
            _buildInProgress(inProgress[i], store.progress(inProgress[i])),
          ],
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 41),
          _buildHeading('Concluídos'),
          const SizedBox(height: 8),
          for (final item in completed) _buildCompletedRow(item),
        ],
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildHeading(String text, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(left: 31, right: 21),
      child: Row(
        children: [
          Text(
            text,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(child: Container(height: 1, color: _lineColor)),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _buildFavoritesFilter() {
    return Semantics(
      button: true,
      selected: _onlyFavorites,
      label: _onlyFavorites ? 'Mostrar todos os cards' : 'Mostrar só os favoritos',
      excludeSemantics: true,
      onTap: _toggleFavoritesFilter,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleFavoritesFilter,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _onlyFavorites
                ? _heartRed.withValues(alpha: 0.16)
                : Colors.transparent,
            border: Border.all(
              color: _onlyFavorites ? _heartRed : _lineColor,
              width: 1.5,
            ),
          ),
          child: Icon(
            _onlyFavorites ? Icons.favorite : Icons.favorite_border,
            size: 16,
            color: _onlyFavorites ? _heartRed : Styles.graySecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSection() {
    return ListenableBuilder(
      listenable: SoftSkillStore.instance,
      builder: (context, child) {
        final items = featuredSoftSkills(
          where: _onlyFavorites
              ? (item) => SoftSkillStore.instance.isFavorite(item.id)
              : null,
        );

        if (items.isEmpty) return _buildEmptyFavorites();

        return SizedBox(
          height: 143,
          child: ListView.separated(
            key: ValueKey(_onlyFavorites),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 31),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 21),
            itemBuilder: (context, index) => _buildFeaturedCard(items[index]),
          ),
        );
      },
    );
  }

  Widget _buildEmptyFavorites() {
    return Container(
      height: 143,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 31),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _lineColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 28, color: Styles.graySecondary),
          const SizedBox(height: 10),
          Text(
            'Nenhum favorito ainda',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Toque no coração de um card para salvá-lo aqui.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedCard(SoftSkill item) {
    final favorite = SoftSkillStore.instance.isFavorite(item.id);

    return Semantics(
      button: true,
      label: item.title,
      onTap: () => _openCourse(item),
      child: GestureDetector(
        onTap: () => _openCourse(item),
        child: Container(
          width: 201,
          height: 143,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Styles.purpleLight, Styles.purplePrimary],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                height: 96,
                child: ExcludeSemantics(
                  child: Image.asset(
                    item.cardAsset,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(item.icon, size: 52, color: Colors.white);
                    },
                  ),
                ),
              ),
              Positioned(
                left: 5,
                top: 0,
                child: _buildHeartBadge(item, favorite),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 14,
                child: ExcludeSemantics(
                  child: Text(
                    item.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeartBadge(SoftSkill item, bool favorite) {
    return Semantics(
      container: true,
      button: true,
      toggled: favorite,
      excludeSemantics: true,
      label: favorite
          ? 'Remover ${item.title} dos favoritos'
          : 'Favoritar ${item.title}',
      onTap: () => _toggleFavorite(item),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggleFavorite(item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: _badgeColor,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                Icons.favorite,
                key: ValueKey(favorite),
                size: 14,
                color: favorite ? _heartRed : Styles.whitePrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInProgress(SoftSkill item, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: SoftSkillVideoCard(
            skill: item,
            progress: progress,
            onTap: () => _openCourse(item),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Text(
            item.title,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 19,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 17),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Text(
            'Descrição',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Text(
            item.description,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 15,
              fontWeight: FontWeight.w300,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedRow(SoftSkill item) {
    return InkWell(
      onTap: () => _openCourse(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 31, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.check_circle, size: 20, color: Styles.purpleLight),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 22, color: Styles.graySecondary),
          ],
        ),
      ),
    );
  }
}