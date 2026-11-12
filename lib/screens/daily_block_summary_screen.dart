import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/daily_blocks_store.dart';
import '../services/daily_plan.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../widgets/achievement_celebration.dart';
import '../widgets/planet_icon.dart';
import 'daily_exercise_screen.dart';

class DailyBlockSummaryScreen extends StatefulWidget {
  final String trailId;
  final int dailyMinutes;

  const DailyBlockSummaryScreen({
    super.key,
    required this.trailId,
    required this.dailyMinutes,
  });

  @override
  State<DailyBlockSummaryScreen> createState() => _DailyBlockSummaryScreenState();
}

class _DailyBlockSummaryScreenState extends State<DailyBlockSummaryScreen> {
  static const String _logoAsset = 'assets/img/nebula-logo.png';
  static const double _logoSize = 48;

  DailyBlock? _block;
  DailyBlock? _next;
  bool _dayCompleted = false;
  int _streak = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([
      DailyBlocksStore.instance.ensureLoaded(),
      TrailProgressStore.instance.ensureLoaded(),
    ]);

    if (!mounted) return;

    final store = DailyBlocksStore.instance;
    final plan = store.currentPlan(widget.dailyMinutes);
    final block = plan.blocks.where((b) => b.trail.id == widget.trailId).firstOrNull;

    if (block == null) {
      Navigator.pop(context);
      return;
    }

    HapticFeedback.mediumImpact();

    setState(() {
      _block = block;
      _next = plan.current;
      _dayCompleted = plan.isCompleted;
      _streak = store.streak;
      _ready = true;
    });

    await AchievementCelebration.showIfAny(context);
  }

  String _exercises(int count) => '$count ${count == 1 ? 'exercício' : 'exercícios'}';

  void _goToNext() {
    final next = _next;

    if (next == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DailyExerciseScreen(
          trailId: next.trail.id,
          dailyMinutes: widget.dailyMinutes,
        ),
      ),
    );
  }

  void _backHome() {
    final navigator = Navigator.of(context);

    navigator.pop();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: _ready
            ? Column(
                children: [
                  const SizedBox(height: 13),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Fechar',
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 24,
                          color: Styles.whitePrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 31),
                      child: _buildBody(),
                    ),
                  ),
                  _buildButtons(),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 112,
      height: 112,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF3C3E5A), width: 1.2),
      ),
      child: Container(
        width: 84,
        height: 84,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Styles.purpleLight, Styles.purplePrimary],
          ),
        ),
        child: Image.asset(
          _logoAsset,
          width: _logoSize,
          height: _logoSize,
          fit: BoxFit.contain,
          semanticLabel: 'Logo do Nebula',
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Resumo do bloco: não carregou $_logoAsset -> $error');
            return const PlanetIcon(size: 44);
          },
        ),
      ),
    );
  }

  Widget _buildBody() {
    final block = _block!;
    final streakLabel = _streak == 1 ? 'dia seguido' : 'dias seguidos';

    return Column(
      children: [
        const SizedBox(height: 28),
        _buildLogo(),
        const SizedBox(height: 28),
        Text(
          'Bloco concluído!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Styles.whitePrimary,
            fontSize: 25,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Você fechou o bloco de hoje\nde ${block.trail.title}.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Styles.graySecondary,
            fontSize: 13.5,
            fontWeight: FontWeight.w300,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: _buildStat('${block.correct}/${block.total}', 'acertos')),
            const SizedBox(width: 14),
            Expanded(child: _buildStat('+${block.xp}', 'XP')),
            const SizedBox(width: 14),
            Expanded(child: _buildStat('$_streak', streakLabel)),
          ],
        ),
        const SizedBox(height: 16),
        _buildNextCard(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStat(String value, String label) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Styles.bgGray,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 11,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextCard() {
    final next = _next;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Styles.bgGray,
        borderRadius: BorderRadius.circular(16),
      ),
      child: next == null
          ? Row(
              children: [
                const Icon(Icons.check_circle, size: 22, color: Styles.purpleLight),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _dayCompleted
                        ? 'Você concluiu todos os blocos de hoje. Volte amanhã!'
                        : 'Sem mais blocos por hoje.',
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Próximo bloco',
                        style: GoogleFonts.poppins(
                          color: Styles.graySecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${next.trail.title} · ${_exercises(next.remaining)}',
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '≈ ${next.remainingMinutes} min',
                  style: GoogleFonts.poppins(
                    color: Styles.purpleLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildButtons() {
    final hasNext = _next != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(31, 12, 31, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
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
                onTap: hasNext ? _goToNext : _backHome,
                child: Center(
                  child: Text(
                    hasNext ? 'Ir para o próximo' : 'Voltar ao início',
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
          if (hasNext) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: _backHome,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF5A5A60), width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  'Voltar ao início',
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
