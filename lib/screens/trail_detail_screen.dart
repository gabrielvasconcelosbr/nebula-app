import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/api_course_data.dart';
import '../models/trail.dart';
import '../services/current_trails.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../widgets/profile_header.dart';
import '../widgets/trail_widgets.dart';
import 'lesson_player_screen.dart';

class TrailDetailScreen extends StatefulWidget {
  final Trail trail;

  const TrailDetailScreen({super.key, required this.trail});

  @override
  State<TrailDetailScreen> createState() => _TrailDetailScreenState();
}

class _TrailDetailScreenState extends State<TrailDetailScreen> {
  static const Color _doneColor = Color(0xFF587DBD);

  Trail get _trail => widget.trail;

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

  Future<void> _openLesson(Lesson lesson) async {
    if (!lesson.hasVideo) {
      _showNoVideo();
      return;
    }

    await TrailProgressStore.instance.start(_trail.id);

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonPlayerScreen(trail: _trail, lesson: lesson),
      ),
    );
  }

  Future<void> _startTrail() async {
    final store = TrailProgressStore.instance;

    await store.start(_trail.id);

    if (!mounted) return;

    final lesson = nextLesson(_trail, store.isLessonDone) ?? _trail.lessons.first;

    await _openLesson(lesson);
  }

  Future<void> _showLessonMenu(Lesson lesson) async {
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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

    await store.setLessonDone(_trail, lesson, result);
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
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: ProfileTopBar(
                  title: _trail.title,
                  onBack: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: 14),
              ListenableBuilder(
                listenable: TrailProgressStore.instance,
                builder: (context, child) => _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final store = TrailProgressStore.instance;
    final completed = store.isCompleted(_trail);
    final started = store.isStarted(_trail.id);
    final done = store.doneCount(_trail);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrailImage(trail: _trail),
              const SizedBox(width: 26),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _trail.title,
                      style: GoogleFonts.poppins(
                        color: Styles.purplePrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildInfoRow(
                      Icons.playlist_play,
                      '${_trail.lessons.length} Aulas',
                    ),
                    _buildInfoRow(Icons.timer_outlined, _trail.duration),
                    if (!completed) ...[
                      const SizedBox(height: 10),
                      _buildStartButton(started ? 'Continuar' : 'Começar'),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeading('Instrutor(a)'),
              const Spacer(),
              if (started || completed)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrailProgressBar(
                      progress: store.progress(_trail),
                      width: 92,
                      height: 15,
                      trackColor: Styles.bgGray,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      completed ? 'Concluído' : '$done de ${_trail.lessons.length}',
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 8,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Row(
            children: [
              _buildInstructorAvatar(),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _trail.instructor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: _buildHeading('Descrição'),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Text(
            _trail.description,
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
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: _buildHeading('Aulas'),
        ),
        const SizedBox(height: 10),
        for (final lesson in _trail.lessons) _buildLessonRow(lesson),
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

  Widget _buildInfoRow(IconData icon, String text) {
    return SizedBox(
      height: 18,
      child: Row(
        children: [
          Icon(icon, size: 14, color: Styles.graySecondary),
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
      ),
    );
  }

  Widget _buildStartButton(String label) {
    return Container(
      width: 100,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Styles.purplePrimary, Color(0xFF848CB8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _startTrail,
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructorAvatar() {
    return Container(
      width: 36,
      height: 36,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Styles.bgGray,
      ),
      child: Image.asset(
        _trail.instructorAsset,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          final several = _trail.instructor == apiInstructorLabel;

          return Icon(
            several ? Icons.groups_rounded : Icons.person_outline,
            size: several ? 22 : 20,
            color: Styles.grayDark,
          );
        },
      ),
    );
  }

  Widget _buildLessonRow(Lesson lesson) {
    final done = TrailProgressStore.instance.isLessonDone(lesson.id);
    final color = done ? _doneColor : Styles.whitePrimary;

    final seconds = lesson.seconds;

    return InkWell(
      onTap: () => _openLesson(lesson),
      child: Padding(
        padding: const EdgeInsets.only(left: 31, right: 26, top: 13, bottom: 13),
        child: Row(
          children: [
            Icon(Icons.play_arrow_rounded, size: 24, color: color),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                lesson.title,
                style: GoogleFonts.poppins(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (seconds != null) ...[
              const SizedBox(width: 8),
              Text(
                formatLessonDuration(seconds),
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
            InkResponse(
              onTap: () => _showLessonMenu(lesson),
              radius: 20,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.more_vert,
                  size: 20,
                  color: Styles.whitePrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}