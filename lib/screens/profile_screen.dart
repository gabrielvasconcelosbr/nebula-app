import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/achievement.dart';
import '../models/note.dart';
import '../services/achievement_service.dart';
import '../services/notes_store.dart';
import '../styles.dart';
import '../widgets/achievement_celebration.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/profile_header.dart';
import 'note_editor_screen.dart';
import 'profile_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<String> _tabs = ['Nível Atual', 'Conquistas', 'Anotações'];
  static const int _level = 1;
  static const int _xp = 30;
  static const int _xpToNextLevel = 100;
  static const int _streakDays = 3;
  static const double _ringSize = 104;
  static const double _ringStroke = 6;

  int _tabIndex = 0;
  Set<String> _unlockedIds = {};

  @override
  void initState() {
    super.initState();
    NotesStore.instance.ensureLoaded();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final unlocked = await AchievementService.unlockedIds();
    if (!mounted) return;

    setState(() => _unlockedIds = unlocked);

    await AchievementCelebration.showIfAny(context);
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ProfileSettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) navigateToTab(context, 0);
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: ProfileTopBar(
                  onBack: () => navigateToTab(context, 0),
                  onSettings: _openSettings,
                ),
              ),
              const SizedBox(height: 40),
              const ProfileHeader(),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildTabs(),
              ),
              Expanded(child: _buildTabContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 45,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Styles.whitePrimary, width: 1),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment(-1 + 2 * _tabIndex / (_tabs.length - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / _tabs.length,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Styles.purpleLight, Styles.purplePrimary],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: List.generate(_tabs.length, (index) {
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _tabIndex = index),
                  child: Center(
                    child: Text(
                      _tabs[index],
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_tabIndex) {
      case 0:
        return _buildLevelTab();
      case 1:
        return _buildAchievementsTab();
      default:
        return _buildNotesTab();
    }
  }

  List<bool> get _weekStudied {
    final todayIndex = DateTime.now().weekday - 1;

    return List.generate(7, (index) {
      final daysAgo = todayIndex - index;
      return daysAgo >= 0 && daysAgo < _streakDays;
    });
  }

  String get _streakLabel {
    if (_streakDays <= 0) return 'Estude hoje para começar';
    if (_streakDays == 1) return '1 dia seguido';
    return '$_streakDays dias seguidos';
  }

  Widget _buildLevelTab() {
    final progress = (_xp / _xpToNextLevel).clamp(0.0, 1.0).toDouble();
    final xpMissing = (_xpToNextLevel - _xp).clamp(0, _xpToNextLevel).toInt();
    final week = _weekStudied;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLevelRing(progress),
                      const SizedBox(width: 22),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Próximo nível',
                            style: GoogleFonts.poppins(
                              color: Styles.graySecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$xpMissing XP',
                                style: GoogleFonts.poppins(
                                  color: Styles.whitePrimary,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'para o Nível ${_level + 1}',
                                style: GoogleFonts.poppins(
                                  color: Styles.graySecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int i = 0; i < week.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                _buildWeekDot(week[i]),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _streakLabel,
                            style: GoogleFonts.poppins(
                              color: Styles.whitePrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLevelRing(double progress) {
    return SizedBox(
      width: _ringSize,
      height: _ringSize,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return CustomPaint(
            painter: _LevelRingPainter(
              progress: value,
              strokeWidth: _ringStroke,
            ),
            child: child,
          );
        },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nível $_level',
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$_xp XP',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekDot(bool studied) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: studied ? Styles.purplePrimary : Colors.transparent,
        border: studied ? null : Border.all(color: Styles.bgGray, width: 1.5),
      ),
    );
  }

  Widget _buildAchievementsTab() {
    final achievements = AchievementService.all;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(28, 28, 30, 24),
      itemCount: achievements.length,
      separatorBuilder: (context, index) => const SizedBox(height: 22),
      itemBuilder: (context, index) {
        final achievement = achievements[index];

        return _buildAchievementTile(
          achievement,
          _unlockedIds.contains(achievement.id),
        );
      },
    );
  }

  Widget _buildAchievementTile(Achievement achievement, bool unlocked) {
    return Row(
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: Transform.scale(
            scale: achievement.imageScale,
            child: Image.asset(
              achievement.imagePath,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.emoji_events_outlined,
                color: Styles.purplePrimary,
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                achievement.title,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                achievement.description,
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _LockIcon(
          open: unlocked,
          color: unlocked ? Styles.purpleLight : Styles.whitePrimary,
        ),
      ],
    );
  }

  void _openNote(Note? note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteEditorScreen(note: note)),
    );
  }

  Future<void> _deleteWithUndo(Note note) async {
    await NotesStore.instance.delete(note.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Anotação excluída.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => NotesStore.instance.save(note),
          ),
        ),
      );
  }

  Widget _buildNotesTab() {
    return ListenableBuilder(
      listenable: NotesStore.instance,
      builder: (context, child) {
        final notes = NotesStore.instance.notes;

        return Stack(
          children: [
            Positioned.fill(
              child: notes.isEmpty ? _buildNotesEmpty() : _buildNotesList(notes),
            ),
            Positioned(
              right: 24,
              bottom: 16,
              child: _buildAddNoteButton(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNotesEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Ainda sem anotações',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 18,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toque no + para criar a primeira.',
            style: GoogleFonts.poppins(
              color: Styles.grayDark,
              fontSize: 12,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesList(List<Note> notes) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
      itemCount: notes.length,
      separatorBuilder: (context, index) => const Divider(
        height: 1,
        thickness: 1,
        color: Styles.bgGray,
      ),
      itemBuilder: (context, index) {
        final note = notes[index];

        return Dismissible(
          key: ValueKey(note.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _deleteWithUndo(note),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 8),
            child: const Icon(
              Icons.delete_outline,
              color: Color(0xFFE57373),
              size: 22,
            ),
          ),
          child: InkWell(
            onTap: () => _openNote(note),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Styles.whitePrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        note.updatedLabel,
                        style: GoogleFonts.poppins(
                          color: Styles.grayDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                  if (note.preview.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddNoteButton() {
    return Tooltip(
      message: 'Nova anotação',
      child: GestureDetector(
        onTap: () => _openNote(null),
        child: Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Styles.purpleLight, Styles.purplePrimary],
            ),
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 26),
        ),
      ),
    );
  }

}

class _LockIcon extends StatelessWidget {
  final bool open;
  final Color color;

  const _LockIcon({required this.open, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _LockPainter(open: open, color: color)),
    );
  }
}

class _LockPainter extends CustomPainter {
  final bool open;
  final Color color;

  _LockPainter({required this.open, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(3, 11, 18, 11),
        const Radius.circular(2),
      ),
      paint,
    );

    final shackle = Path()
      ..moveTo(7, 11)
      ..lineTo(7, 7)
      ..arcToPoint(
        open ? const Offset(16.9, 6) : const Offset(17, 7),
        radius: const Radius.circular(5),
      );

    if (!open) shackle.lineTo(17, 11);

    canvas.drawPath(shackle, paint);
  }

  @override
  bool shouldRepaint(_LockPainter oldDelegate) {
    return oldDelegate.open != open || oldDelegate.color != color;
  }
}

class _LevelRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  _LevelRingPainter({required this.progress, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final track = Paint()
      ..color = Styles.bgGray
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawOval(rect, track);

    if (progress <= 0) return;

    final radius = rect.width / 2;
    final cap = (strokeWidth / 2) / radius;
    final sweep = 2 * math.pi * progress;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: sweep + 2 * cap,
        colors: const [Styles.purpleLight, Styles.purplePrimary],
        transform: GradientRotation(-math.pi / 2 - cap),
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(_LevelRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}