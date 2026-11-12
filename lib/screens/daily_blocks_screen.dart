import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/daily_blocks_store.dart';
import '../services/daily_plan.dart';
import '../services/quiz_storage.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../utils/feedback_colors.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/soft_skills_top_bar.dart';
import '../widgets/streak_week.dart';
import '../widgets/trail_widgets.dart';
import 'daily_exercise_screen.dart';

class DailyBlocksScreen extends StatefulWidget {
  const DailyBlocksScreen({super.key});

  @override
  State<DailyBlocksScreen> createState() => _DailyBlocksScreenState();
}

class _DailyBlocksScreenState extends State<DailyBlocksScreen> {
  static const Color _lineColor = Color(0xFF3C3C3C);
  static const Color _heroButtonText = Color(0xFF3C46AA);
  static const Color _heroSoftText = Color(0xFFEBEEFF);

  int _dailyMinutes = defaultDailyMinutes;

  @override
  void initState() {
    super.initState();
    DailyBlocksStore.instance.ensureLoaded();
    TrailProgressStore.instance.ensureLoaded();
    _loadDailyMinutes();
  }

  Future<void> _loadDailyMinutes() async {
    final result = await QuizStorage.load();
    final minutes = result?.dailyMinutes;

    if (!mounted || minutes == null || minutes <= 0) return;

    setState(() => _dailyMinutes = minutes);
  }

  void _openBlock(DailyBlock block) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DailyExerciseScreen(
          trailId: block.trail.id,
          dailyMinutes: _dailyMinutes,
        ),
      ),
    );
  }

  String _exercises(int count) => '$count ${count == 1 ? 'exercício' : 'exercícios'}';

  String _remainingLabel(DailyBlock block) {
    final verb = block.remaining == 1 ? 'Falta' : 'Faltam';
    return '$verb ${_exercises(block.remaining)} · ≈ ${block.remainingMinutes} min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              DailyBlocksStore.instance,
              TrailProgressStore.instance,
            ]),
            builder: (context, child) => _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final plan = DailyBlocksStore.instance.currentPlan(_dailyMinutes);
    final current = plan.current;
    final others = plan.others;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 36),
        const SoftSkillsTopBar(title: 'Blocos do Dia', centered: true),
        const SizedBox(height: 34),
        _buildWeekCard(),
        const SizedBox(height: 18),
        if (plan.isEmpty)
          _buildEmptyState()
        else ...[
          if (current != null) _buildHero(current) else _buildDoneCard(),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 22),
            _buildHeading('Também hoje'),
            const SizedBox(height: 14),
            for (final block in others) _buildBlockRow(block),
          ],
          const SizedBox(height: 12),
          _buildGoalCard(plan),
        ],
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 31, right: 21),
      child: Row(
        children: [
          Text(
            text,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Container(height: 1, color: _lineColor)),
        ],
      ),
    );
  }

  Widget _buildWeekCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 31),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: Styles.bgGray,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Sua semana',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(),
              Text(
                streakLabel(DailyBlocksStore.instance.streak),
                style: GoogleFonts.poppins(
                  color: Styles.purpleLight,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const StreakWeek(dotSize: 22, showLetters: true),
        ],
      ),
    );
  }

  BoxDecoration _heroDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Styles.purpleLight, Styles.purplePrimary],
      ),
    );
  }

  Widget _buildHero(DailyBlock block) {
    final started = block.isStarted;
    final progress = block.total == 0 ? 0.0 : block.answered / block.total;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 31),
      padding: const EdgeInsets.all(22),
      decoration: _heroDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            started ? 'CONTINUAR DE ONDE PAROU' : 'PRÓXIMO BLOCO',
            style: GoogleFonts.poppins(
              color: _heroSoftText,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            block.trail.title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            started
                ? _remainingLabel(block)
                : '${_exercises(block.total)} · ≈ ${block.remainingMinutes} min',
            style: GoogleFonts.poppins(
              color: _heroSoftText,
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.35)),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${block.answered} de ${block.total} exercícios',
            style: GoogleFonts.poppins(
              color: _heroSoftText,
              fontSize: 11,
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _openBlock(block),
                child: Center(
                  child: Text(
                    started ? 'Continuar' : 'Começar',
                    style: GoogleFonts.poppins(
                      color: _heroButtonText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoneCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 31),
      padding: const EdgeInsets.all(22),
      decoration: _heroDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 36, color: Colors.white),
          const SizedBox(height: 10),
          Text(
            'Dia fechado!',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Você concluiu todos os blocos de hoje. Volte amanhã para novos exercícios.',
            style: GoogleFonts.poppins(
              color: _heroSoftText,
              fontSize: 13.5,
              fontWeight: FontWeight.w300,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockRow(DailyBlock block) {
    final completed = block.isCompleted;
    final started = block.isStarted;

    return Padding(
      padding: const EdgeInsets.only(left: 31, right: 31, bottom: 14),
      child: Semantics(
        button: !completed,
        label: completed
            ? '${block.trail.title}, bloco concluído'
            : '${block.trail.title}, ${_exercises(block.remaining)}',
        excludeSemantics: true,
        onTap: completed ? null : () => _openBlock(block),
        child: Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Styles.bgGray,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              TrailImage(trail: block.trail, width: 56, height: 52),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      block.trail.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (completed)
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: FeedbackColors.correct,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Concluído',
                            style: GoogleFonts.poppins(
                              color: FeedbackColors.correct,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        started
                            ? _remainingLabel(block)
                            : '${_exercises(block.total)} · ≈ ${block.remainingMinutes} min',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Styles.graySecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                  ],
                ),
              ),
              if (!completed) ...[
                const SizedBox(width: 8),
                _buildPill(started ? 'Continuar' : 'Começar', () => _openBlock(block)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPill(String label, VoidCallback onTap) {
    return Container(
      height: 28,
      constraints: const BoxConstraints(minWidth: 78),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Styles.purplePrimary, Color(0xFF848CB8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(DailyPlan plan) {
    final progress = plan.totalExercises == 0
        ? 0.0
        : plan.answeredExercises / plan.totalExercises;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 31),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: Styles.bgGray,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Meta de hoje',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(),
              Text(
                '${plan.answeredExercises} de ${plan.totalExercises}',
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.12)),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Styles.purplePrimary, Styles.purpleLight],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '≈ ${plan.totalMinutes} min · ${_exercises(plan.totalExercises)}',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 31),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _lineColor, width: 1.2),
      ),
      child: Column(
        children: [
          Icon(Icons.menu_book_outlined, size: 34, color: Styles.graySecondary),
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
            'Comece uma trilha para liberar os exercícios do dia.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 13,
              fontWeight: FontWeight.w300,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          _buildPill('Ver trilhas', () => navigateToTab(context, 2)),
        ],
      ),
    );
  }
}
