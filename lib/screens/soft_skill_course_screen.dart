import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/soft_skill.dart';
import '../services/soft_skill_store.dart';
import '../styles.dart';
import '../widgets/soft_skill_video_card.dart';
import '../widgets/soft_skills_top_bar.dart';
import 'soft_skill_player_screen.dart';

class SoftSkillCourseScreen extends StatefulWidget {
  final SoftSkill skill;

  const SoftSkillCourseScreen({super.key, required this.skill});

  @override
  State<SoftSkillCourseScreen> createState() => _SoftSkillCourseScreenState();
}

class _SoftSkillCourseScreenState extends State<SoftSkillCourseScreen> {
  static const Color _doneColor = Color(0xFF587DBD);

  SoftSkill get _skill => widget.skill;

  @override
  void initState() {
    super.initState();
    SoftSkillStore.instance.ensureLoaded();
  }

  void _showNoVideo() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('O vídeo deste módulo ainda não foi adicionado.'),
        ),
      );
  }

  Future<void> _openModule(SoftSkillModule module) async {
    if (!module.hasVideo) {
      _showNoVideo();
      return;
    }

    await SoftSkillStore.instance.start(_skill.id);

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SoftSkillPlayerScreen(skill: _skill, module: module),
      ),
    );
  }

  Future<void> _startCourse() async {
    final store = SoftSkillStore.instance;

    await store.start(_skill.id);

    if (!mounted) return;

    final next = _skill.modules.firstWhere(
      (module) => !store.isModuleDone(module.id),
      orElse: () => _skill.modules.first,
    );

    await _openModule(next);
  }

  Future<void> _showModuleMenu(SoftSkillModule module) async {
    final store = SoftSkillStore.instance;
    final done = store.isModuleDone(module.id);

    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Styles.bgGray,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: InkWell(
              onTap: () => Navigator.pop(sheetContext, !done),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    Icon(
                      done ? Icons.undo : Icons.check_circle_outline,
                      color: Styles.whitePrimary,
                      size: 22,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      done ? 'Marcar como não concluído' : 'Marcar como concluído',
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (result == null) return;

    HapticFeedback.selectionClick();
    await store.setModuleDone(_skill, module, result);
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
              SoftSkillsTopBar(title: _skill.title),
              const SizedBox(height: 24),
              ListenableBuilder(
                listenable: SoftSkillStore.instance,
                builder: (context, child) => _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final store = SoftSkillStore.instance;
    final completed = store.isCompleted(_skill);
    final started = store.isStarted(_skill.id);
    final done = store.doneCount(_skill);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: SoftSkillVideoCard(
            skill: _skill,
            progress: store.progress(_skill),
            onTap: _startCourse,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Row(
            children: [
              _buildInfoItem(Icons.playlist_play, '${_skill.modules.length} módulos'),
              const SizedBox(width: 18),
              _buildInfoItem(Icons.timer_outlined, _skill.durationLabel),
              const Spacer(),
              if (completed || started)
                Text(
                  completed ? 'Concluído' : '$done de ${_skill.modules.length}',
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          ),
        ),
        if (!completed) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 31),
            child: _buildStartButton(started ? 'Continuar' : 'Começar'),
          ),
        ],
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: _buildHeading('Descrição'),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: Text(
            _skill.description,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 15,
              fontWeight: FontWeight.w300,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 31),
          child: _buildHeading('Módulos'),
        ),
        const SizedBox(height: 8),
        for (final module in _skill.modules) _buildModuleRow(module),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildHeading(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: Styles.whitePrimary,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Styles.graySecondary),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.poppins(
            color: Styles.graySecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton(String label) {
    return Container(
      width: 150,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Styles.purplePrimary, Color(0xFF848CB8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _startCourse,
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModuleRow(SoftSkillModule module) {
    final done = SoftSkillStore.instance.isModuleDone(module.id);
    final color = done ? _doneColor : Styles.whitePrimary;

    return InkWell(
      onTap: () => _openModule(module),
      child: Padding(
        padding: const EdgeInsets.only(left: 31, right: 18, top: 4, bottom: 4),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.play_arrow_rounded,
              size: 24,
              color: color,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    style: GoogleFonts.poppins(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    done ? '${module.durationLabel} · concluído' : module.durationLabel,
                    style: GoogleFonts.poppins(
                      color: Styles.graySecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showModuleMenu(module),
              tooltip: 'Opções de ${module.title}',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.more_vert,
                size: 20,
                color: Styles.whitePrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}