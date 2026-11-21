import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/trails_data.dart';
import '../models/trail.dart';
import '../services/current_trails.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../utils/feedback_colors.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/soft_skills_top_bar.dart';
import '../widgets/trail_widgets.dart';
import 'lesson_player_screen.dart';

class CurrentTrailScreen extends StatefulWidget {
  const CurrentTrailScreen({super.key});

  @override
  State<CurrentTrailScreen> createState() => _CurrentTrailScreenState();
}

class _CurrentTrailScreenState extends State<CurrentTrailScreen> {
  static const Color _doneColor = Color(0xFF587DBD);
  static const Color _barColor = Color(0xFF212124);
  static const Color _outlineColor = Color(0xFF5A5A60);

  String? _selectedId;

  @override
  void initState() {
    super.initState();
    TrailProgressStore.instance.ensureLoaded();
  }

  void _showNoVideo() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('O vídeo desta aula ainda não foi adicionado.'),
        ),
      );
  }

  Future<void> _openLesson(Trail trail, Lesson lesson) async {
    if (!lesson.hasVideo) {
      _showNoVideo();
      return;
    }

    await TrailProgressStore.instance.start(trail.id);

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonPlayerScreen(trail: trail, lesson: lesson),
      ),
    );
  }

  Future<void> _continue(Trail trail) async {
    final store = TrailProgressStore.instance;

    await store.start(trail.id);

    if (!mounted) return;

    final lesson = nextLesson(trail, store.isLessonDone) ?? trail.lessons.first;

    await _openLesson(trail, lesson);
  }

  void _select(Trail trail) {
    if (trail.id == _selectedId) return;

    HapticFeedback.selectionClick();
    setState(() => _selectedId = trail.id);
  }

  Future<void> _showLessonMenu(Trail trail, Lesson lesson) async {
    final store = TrailProgressStore.instance;
    final done = store.isLessonDone(lesson.id);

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
                      done ? 'Marcar como não concluída' : 'Marcar como concluída',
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
    await store.setLessonDone(trail, lesson, result);

    if (!mounted || !store.isCompleted(trail)) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Você concluiu a trilha ${trail.title}.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: TrailProgressStore.instance,
          builder: (context, child) => _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final store = TrailProgressStore.instance;
    final current = store.inProgress(trails);

    if (current.isEmpty) return _buildEmpty();

    final selected = current.firstWhere(
      (trail) => trail.id == _selectedId,
      orElse: () => current.first,
    );
    final next = nextLesson(selected, store.isLessonDone);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 36),
                const SoftSkillsTopBar(title: 'Trilha Atual', centered: true),
                const SizedBox(height: 22),
                _buildChips(current, selected),
                const SizedBox(height: 24),
                _buildHeader(selected),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 31),
                  child: Text(
                    'Aulas',
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final lesson in selected.lessons)
                  _buildLessonRow(selected, lesson, lesson.id == next?.id),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        _buildBottomBar(selected, next),
      ],
    );
  }

  Widget _buildChips(List<Trail> current, Trail selected) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 31),
        itemCount: current.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final trail = current[index];
          return _buildChip(trail, trail.id == selected.id);
        },
      ),
    );
  }

  Widget _buildChip(Trail trail, bool selected) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Trilha ${trail.title}',
      excludeSemantics: true,
      onTap: () => _select(trail),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _select(trail),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: selected
                ? const LinearGradient(
                    colors: [Styles.purplePrimary, Color(0xFF848CB8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            border: selected ? null : Border.all(color: _outlineColor, width: 1.4),
          ),
          child: Text(
            trail.title,
            style: GoogleFonts.poppins(
              color: selected ? Styles.whitePrimary : Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Trail trail) {
    final store = TrailProgressStore.instance;
    final total = trail.lessons.length;
    final done = store.doneCount(trail);
    final percent = (store.progress(trail) * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 31),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrailImage(trail: trail, width: 72, height: 72),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trail.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Styles.purplePrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$total aulas · ${trail.duration}',
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return TrailProgressBar(
                      progress: store.progress(trail),
                      width: constraints.maxWidth,
                      height: 15,
                      trackColor: Styles.bgGray,
                    );
                  },
                ),
                const SizedBox(height: 4),
                Text(
                  '$done de $total aulas · $percent%',
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonRow(Trail trail, Lesson lesson, bool isNext) {
    final done = TrailProgressStore.instance.isLessonDone(lesson.id);
    final color = done ? _doneColor : Styles.whitePrimary;

    final row = Row(
      children: [
        Icon(
          done ? Icons.check_circle : Icons.play_arrow_rounded,
          size: 24,
          color: color,
          semanticLabel: done ? 'Concluída' : (isNext ? 'Próxima aula' : 'Assistir'),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            lesson.title,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: 15,
              fontWeight: isNext ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        if (isNext)
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Styles.purplePrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Próxima',
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        IconButton(
          onPressed: () => _showLessonMenu(trail, lesson),
          tooltip: 'Opções de ${lesson.title}',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.more_vert, size: 20, color: Styles.whitePrimary),
        ),
      ],
    );

    if (isNext) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
        child: Material(
          color: FeedbackColors.selectedBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Styles.purpleLight, width: 1.4),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openLesson(trail, lesson),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 4, 2, 4),
              child: row,
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: () => _openLesson(trail, lesson),
      child: Padding(
        padding: const EdgeInsets.only(left: 31, right: 18, top: 4, bottom: 4),
        child: row,
      ),
    );
  }

  Widget _buildBottomBar(Trail trail, Lesson? next) {
    final index = next == null
        ? trail.lessons.length
        : trail.lessons.indexWhere((lesson) => lesson.id == next.id) + 1;

    return Container(
      width: double.infinity,
      color: _barColor,
      padding: const EdgeInsets.fromLTRB(31, 14, 31, 14),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Styles.purplePrimary, Color(0xFF848CB8)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => _continue(trail),
            child: Center(
              child: Text(
                'Continuar · Aula $index',
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 36),
          const SoftSkillsTopBar(title: 'Trilha Atual', centered: true),
          const SizedBox(height: 40),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 31),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF3C3C3C), width: 1.2),
            ),
            child: Column(
              children: [
                Icon(Icons.school_outlined, size: 34, color: Styles.graySecondary),
                const SizedBox(height: 12),
                Text(
                  'Nenhuma trilha em andamento',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Comece uma trilha para acompanhar o seu percurso por aqui.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  height: 32,
                  constraints: const BoxConstraints(minWidth: 110),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Styles.purplePrimary, Color(0xFF848CB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => navigateToTab(context, 2),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Center(
                          child: Text(
                            'Ver trilhas',
                            style: GoogleFonts.poppins(
                              color: Styles.whitePrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
