import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/exercise.dart';
import '../services/daily_blocks_store.dart';
import '../services/daily_plan.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../utils/feedback_colors.dart';
import 'daily_block_summary_screen.dart';

enum _OptionState { idle, selected, correct, wrong }

class DailyExerciseScreen extends StatefulWidget {
  final String trailId;
  final int dailyMinutes;

  const DailyExerciseScreen({
    super.key,
    required this.trailId,
    required this.dailyMinutes,
  });

  @override
  State<DailyExerciseScreen> createState() => _DailyExerciseScreenState();
}

class _DailyExerciseScreenState extends State<DailyExerciseScreen> {
  static const Color _ringColor = Color(0xFF5A5A60);
  static const Color _trackColor = Color(0xFF46464A);

  DailyBlock? _block;
  bool _ready = false;
  int _index = 0;
  int? _selected;
  List<int> _picked = [];
  List<int> _order = [];
  bool _checked = false;
  bool _correct = false;

  DailyBlock get _currentBlock => _block!;

  Exercise get _exercise => _currentBlock.exercises[_index];

  bool get _isLast => _index == _currentBlock.total - 1;

  bool get _canCheck {
    if (_exercise.type == ExerciseType.ordering) {
      return _picked.length == _exercise.options.length;
    }

    return _selected != null;
  }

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

    final plan = DailyBlocksStore.instance.currentPlan(widget.dailyMinutes);
    final block = plan.blocks.where((b) => b.trail.id == widget.trailId).firstOrNull;

    if (block == null) {
      Navigator.pop(context);
      return;
    }

    final start = block.exercises.indexWhere((e) => !block.isAnswered(e));

    if (start == -1) {
      _openSummary();
      return;
    }

    setState(() {
      _block = block;
      _index = start;
      _prepare();
      _ready = true;
    });
  }

  void _prepare() {
    _selected = null;
    _picked = [];
    _checked = false;
    _correct = false;
    _order = _exercise.presentationOrder();
  }

  void _select(int optionIndex) {
    if (_checked) return;

    setState(() => _selected = optionIndex);
  }

  void _togglePick(int optionIndex) {
    if (_checked) return;

    setState(() {
      _picked = _picked.contains(optionIndex)
          ? [
              for (final picked in _picked)
                if (picked != optionIndex) picked,
            ]
          : [..._picked, optionIndex];
    });
  }

  bool _isCorrect(Exercise exercise) {
    if (exercise.type == ExerciseType.ordering) {
      final expected = List<int>.generate(exercise.options.length, (i) => i);
      return listEquals(_picked, expected);
    }

    return _selected == exercise.answer;
  }

  void _check() {
    if (_checked || !_canCheck) return;

    final exercise = _exercise;
    final correct = _isCorrect(exercise);

    setState(() {
      _checked = true;
      _correct = correct;
    });

    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }

    DailyBlocksStore.instance.recordAnswer(
      exercise.id,
      correct,
      completesBlock: _isLast,
    );
  }

  void _openSummary() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DailyBlockSummaryScreen(
          trailId: widget.trailId,
          dailyMinutes: widget.dailyMinutes,
        ),
      ),
    );
  }

  void _next() {
    if (_isLast) {
      _openSummary();
      return;
    }

    setState(() {
      _index++;
      _prepare();
    });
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
                  _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 31),
                      child: _buildBody(),
                    ),
                  ),
                  _buildBottom(),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildTopBar() {
    final total = _currentBlock.total;

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          const SizedBox(width: 16),
          IconButton(
            onPressed: () => Navigator.pop(context),
            tooltip: 'Fechar',
            icon: const Icon(Icons.close_rounded, size: 24, color: Styles.whitePrimary),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              label: 'Exercício ${_index + 1} de $total',
              excludeSemantics: true,
              child: Row(
                children: [
                  for (int i = 0; i < total; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 7,
                        margin: EdgeInsets.only(right: i == total - 1 ? 0 : 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3.5),
                          color: i <= _index ? null : _trackColor,
                          gradient: i <= _index
                              ? const LinearGradient(
                                  colors: [Styles.purplePrimary, Styles.purpleLight],
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${_index + 1}/$total',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 31),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final exercise = _exercise;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: Styles.purpleLight, width: 1.2),
              ),
              child: Text(
                _currentBlock.trail.title,
                style: GoogleFonts.poppins(
                  color: Styles.purpleLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                exercise.typeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          exercise.prompt,
          style: GoogleFonts.poppins(
            color: Styles.whitePrimary,
            fontSize: 21,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        if (exercise.type == ExerciseType.ordering)
          for (final optionIndex in _order) _buildOrderingCard(exercise, optionIndex)
        else
          for (int i = 0; i < exercise.options.length; i++) _buildChoiceCard(exercise, i),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildChoiceCard(Exercise exercise, int index) {
    final _OptionState state;

    if (!_checked) {
      state = _selected == index ? _OptionState.selected : _OptionState.idle;
    } else if (index == exercise.answer) {
      state = _OptionState.correct;
    } else if (index == _selected) {
      state = _OptionState.wrong;
    } else {
      state = _OptionState.idle;
    }

    return _buildOptionCard(
      text: exercise.options[index],
      state: state,
      leading: _buildLeading(state, 'ABCD'[index]),
      semanticsLabel: 'Opção ${'ABCD'[index]}: ${exercise.options[index]}',
      onTap: () => _select(index),
    );
  }

  Widget _buildOrderingCard(Exercise exercise, int optionIndex) {
    final position = _picked.indexOf(optionIndex);
    final picked = position != -1;
    final _OptionState state;

    if (!picked) {
      state = _OptionState.idle;
    } else if (!_checked) {
      state = _OptionState.selected;
    } else {
      state = position == optionIndex ? _OptionState.correct : _OptionState.wrong;
    }

    return _buildOptionCard(
      text: exercise.options[optionIndex],
      state: state,
      leading: _buildLeading(state, picked ? '${position + 1}' : '', numbered: picked),
      semanticsLabel: picked
          ? '${exercise.options[optionIndex]}, posição ${position + 1}'
          : exercise.options[optionIndex],
      onTap: () => _togglePick(optionIndex),
    );
  }

  Widget _buildLeading(_OptionState state, String label, {bool numbered = false}) {
    const size = 28.0;

    if (!numbered && state == _OptionState.correct) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: FeedbackColors.correct),
        child: Icon(Icons.check, size: 17, color: Styles.bgBlack),
      );
    }

    if (!numbered && state == _OptionState.wrong) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: FeedbackColors.wrong),
        child: Icon(Icons.close, size: 17, color: Styles.bgBlack),
      );
    }

    if (numbered) {
      final fill = switch (state) {
        _OptionState.correct => FeedbackColors.correct,
        _OptionState.wrong => FeedbackColors.wrong,
        _ => Styles.purpleLight,
      };

      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: Styles.bgBlack,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final ring = state == _OptionState.selected ? Styles.purpleLight : _ringColor;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 1.6),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: ring,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String text,
    required _OptionState state,
    required Widget leading,
    required String semanticsLabel,
    required VoidCallback onTap,
  }) {
    final Color background;
    final Color? border;

    switch (state) {
      case _OptionState.idle:
        background = Styles.bgGray;
        border = null;
      case _OptionState.selected:
        background = FeedbackColors.selectedBackground;
        border = Styles.purpleLight;
      case _OptionState.correct:
        background = FeedbackColors.correctBackground;
        border = FeedbackColors.correct;
      case _OptionState.wrong:
        background = FeedbackColors.wrongBackground;
        border = FeedbackColors.wrong;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        selected: state == _OptionState.selected,
        label: semanticsLabel,
        excludeSemantics: true,
        onTap: _checked ? null : onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _checked ? null : onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
              border: border == null ? null : Border.all(color: border, width: 1.6),
            ),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    text,
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _bannerBody(Exercise exercise) {
    if (_correct) return exercise.explanation;

    if (exercise.type == ExerciseType.ordering) {
      final order = exercise.options.join(' → ');
      return 'Ordem certa: $order. ${exercise.explanation}';
    }

    return 'A resposta certa é “${exercise.options[exercise.answer]}”. ${exercise.explanation}';
  }

  Widget _buildBanner() {
    final exercise = _exercise;
    final color = _correct ? FeedbackColors.correct : FeedbackColors.wrong;
    final background = _correct
        ? FeedbackColors.correctBackground
        : FeedbackColors.wrongBackground;
    final bodyColor = _correct ? FeedbackColors.correctText : FeedbackColors.wrongText;

    return Padding(
      key: const ValueKey('banner'),
      padding: const EdgeInsets.only(bottom: 24),
      child: Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                    child: Icon(
                      _correct ? Icons.check : Icons.close,
                      size: 16,
                      color: Styles.bgBlack,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _correct ? 'Correto!' : 'Quase lá!',
                    style: GoogleFonts.poppins(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (_correct)
                    Text(
                      '+$xpPerCorrect XP',
                      style: GoogleFonts.poppins(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _bannerBody(exercise),
                style: GoogleFonts.poppins(
                  color: bodyColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottom() {
    final enabled = _checked || _canCheck;
    final label = _checked ? (_isLast ? 'Ver resumo' : 'Continuar') : 'Verificar';

    return Padding(
      padding: const EdgeInsets.fromLTRB(31, 12, 31, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _checked
                  ? _buildBanner()
                  : const SizedBox(key: ValueKey('empty'), width: double.infinity),
            ),
          ),
          Opacity(
            opacity: enabled ? 1 : 0.4,
            child: Container(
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
                  onTap: enabled ? (_checked ? _next : _check) : null,
                  child: Center(
                    child: Text(
                      label,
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
          ),
        ],
      ),
    );
  }
}
