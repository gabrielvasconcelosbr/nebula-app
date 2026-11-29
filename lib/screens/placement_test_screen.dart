import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/placement_question.dart';
import '../models/trail.dart';
import '../services/placement_test.dart';
import '../services/trail_progress_store.dart';
import '../services/trail_start.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/gradient_action_button.dart';

/// Teste de nivelamento de um curso.
/// Ao fechar, devolve true se a pessoa confirmou o ponto de partida.
class PlacementTestScreen extends StatefulWidget {
  final Trail trail;

  const PlacementTestScreen({super.key, required this.trail});

  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  static const PlacementTest _test = PlacementTest();
  static const int _dontKnow = -1;
  static const Color _lineColor = Color(0xFF3C3C44);

  late final List<PlacementQuestion> _questions = _test.questionsFor(widget.trail);
  final Map<PlacementQuestion, int?> _answers = {};
  int _index = 0;
  int? _selected;
  bool _busy = false;
  bool _saving = false;

  bool get _finished => _index >= _questions.length;

  int get _correctCount {
    return _questions.where((q) => _answers[q] == q.correctIndex).length;
  }

  TrailStart get _result {
    final level = _test.levelFrom(_questions, _answers);
    return const TrailStartCalculator().startAtLevel(widget.trail, level);
  }

  Future<void> _choose(int option) async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _selected = option;
      _answers[_questions[_index]] = option == _dontKnow ? null : option;
    });

    // Uma pausa curta para a pessoa ver a opção marcada.
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    setState(() {
      _index++;
      _selected = null;
      _busy = false;
    });
  }

  void _back() {
    if (_busy) return;

    if (_index == 0 || _finished) {
      Navigator.pop(context, false);
      return;
    }

    setState(() {
      _index--;
      _selected = null;
    });
  }

  void _restart() {
    setState(() {
      _answers.clear();
      _index = 0;
      _selected = null;
    });
  }

  Future<void> _confirm(TrailStart start) async {
    if (_saving) return;

    setState(() => _saving = true);
    await TrailProgressStore.instance.skipFirstLessons(widget.trail, start.lessonIndex);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0 || _finished,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: IconButton(
                  onPressed: _busy ? null : _back,
                  icon: const BackIcon(size: 18),
                  tooltip: 'Voltar',
                ),
              ),
              if (!_finished) ...[
                _buildProgress(),
                const SizedBox(height: 12),
                _buildLabel(),
              ],
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey(_index),
                    child: _finished
                        ? _buildResult()
                        : _buildQuestion(_questions[_index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          for (int i = 0; i < _questions.length; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= _index ? Styles.purplePrimary : Styles.grayDark,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLabel() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        'Pergunta ${_index + 1} de ${_questions.length} · Nivelamento em ${widget.trail.title}',
        style: GoogleFonts.poppins(color: Styles.purplePrimary, fontSize: 12),
      ),
    );
  }

  Widget _buildQuestion(PlacementQuestion question) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.prompt,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w300,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 28),
          for (int i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildOption(question.options[i], i, filled: true),
            ),
          const SizedBox(height: 4),
          _buildOption('Não sei', _dontKnow, filled: false),
        ],
      ),
    );
  }

  Widget _buildOption(String label, int value, {required bool filled}) {
    final selected = _selected == value;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _choose(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: filled
                ? const LinearGradient(
                    colors: [Styles.purplePrimary, Styles.purpleSecondary],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            border: Border.all(
              color: selected
                  ? Styles.purpleLight
                  : (filled ? Colors.transparent : _lineColor),
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: filled ? Styles.whitePrimary : Styles.graySecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    final start = _result;
    final title = start.skipsLessons
        ? 'Você já conhece o começo deste curso'
        : 'Vamos começar do início';
    final message = start.skipsLessons
        ? 'Com base nas suas respostas, as ${start.lessonIndex} primeiras aulas '
            'serão marcadas como concluídas. Você pode desmarcar qualquer uma.'
        : 'A aula 1 é o melhor ponto de partida para você neste curso.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF32385E),
                  ),
                  child: Icon(
                    start.skipsLessons ? Icons.rocket_launch_outlined : Icons.flag_outlined,
                    size: 40,
                    color: Styles.purpleLight,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  '$_correctCount de ${_questions.length} acertos',
                  style: GoogleFonts.poppins(
                    color: Styles.purpleLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w300,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          GradientActionButton(
            label: start.skipsLessons
                ? 'Começar pela aula ${start.lessonNumber}'
                : 'Começar do início',
            onPressed: _saving ? null : () => _confirm(start),
            showArrow: true,
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _saving ? null : _restart,
            child: Text(
              'Refazer o teste',
              style: GoogleFonts.poppins(
                color: Styles.purpleLight,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}