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
  static const Color _fieldColor = Color(0xFF252527);
  static const Color _codeBackground = Color(0xFF141416);
  static const TextStyle _codeStyle = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['Courier New', 'Courier'],
    fontSize: 14,
    height: 1.5,
    color: Styles.whitePrimary,
  );

  late final List<PlacementQuestion> _questions = _test.questionsFor(widget.trail);
  final Map<PlacementQuestion, Object?> _answers = {};
  final TextEditingController _textController = TextEditingController();
  final Set<int> _marked = {};
  int _index = 0;
  int? _selected;
  bool _busy = false;
  bool _saving = false;

  bool get _finished => _index >= _questions.length;

  PlacementQuestion get _current => _questions[_index];

  int get _correctCount {
    return _questions.where((q) => _test.isCorrect(q, _answers[q])).length;
  }

  TrailStart get _result {
    final level = _test.levelFrom(_questions, _answers);
    return const TrailStartCalculator().startAtLevel(widget.trail, level);
  }

  @override
  void initState() {
    super.initState();
    // Redesenha a tela ao digitar, para acender ou apagar o botão "Confirmar".
    _textController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  /// Prepara a pergunta atual, trazendo de volta a resposta já dada, se houver.
  void _loadCurrent() {
    _selected = null;
    _marked.clear();
    _textController.clear();

    if (_finished) return;

    final previous = _answers[_current];
    if (previous is Set<int>) _marked.addAll(previous);
    if (previous is String) _textController.text = previous;
  }

  Future<void> _advance(Object? answer) async {
    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
      _answers[_current] = answer;
    });

    // Uma pausa curta para a pessoa ver a resposta marcada.
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    setState(() {
      _index++;
      _busy = false;
      _loadCurrent();
    });
  }

  void _chooseSingle(int option) {
    if (_busy) return;

    setState(() => _selected = option);
    _advance(option == _dontKnow ? null : option);
  }

  void _toggleMarked(int option) {
    if (_busy) return;

    setState(() {
      if (!_marked.remove(option)) _marked.add(option);
    });
  }

  void _confirmMultiple() {
    if (_busy || _marked.isEmpty) return;
    _advance(Set<int>.of(_marked));
  }

  void _confirmOpen() {
    if (_busy || _textController.text.trim().isEmpty) return;
    _advance(_textController.text);
  }

  void _answerDontKnow() {
    if (_busy) return;

    setState(() => _selected = _dontKnow);
    _advance(null);
  }

  void _back() {
    if (_busy) return;

    if (_index == 0 || _finished) {
      Navigator.pop(context, false);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _index--;
      _loadCurrent();
    });
  }

  void _restart() {
    setState(() {
      _answers.clear();
      _index = 0;
      _loadCurrent();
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
                    child: _finished ? _buildResult() : _buildQuestion(_current),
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
                margin: const EdgeInsets.symmetric(horizontal: 2),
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
    // O que vem depois de uma linha em branco no enunciado é código.
    final parts = question.prompt.split('\n\n');
    final text = parts.first;
    final code = parts.skip(1).join('\n\n');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTypeTag(question),
          const SizedBox(height: 12),
          Text(
            text,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 20,
              fontWeight: FontWeight.w300,
              height: 1.35,
            ),
          ),
          if (code.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildCodeBox(code),
          ],
          const SizedBox(height: 24),
          ...switch (question.type) {
            QuestionType.single => _buildSingle(question),
            QuestionType.multiple => _buildMultiple(question),
            QuestionType.open => _buildOpen(question),
          },
        ],
      ),
    );
  }

  Widget _buildTypeTag(PlacementQuestion question) {
    final label = switch (question.type) {
      QuestionType.single => 'Escolha uma opção',
      QuestionType.multiple => 'Mais de uma resposta',
      QuestionType.open => question.isCode ? 'Complete o código' : 'Resposta aberta',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF32385E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: Styles.purpleLight,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCodeBox(String code) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _codeBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _lineColor),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(code, style: _codeStyle),
      ),
    );
  }

  List<Widget> _buildSingle(PlacementQuestion question) {
    return [
      for (int i = 0; i < question.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildOption(
            question.options[i],
            selected: _selected == i,
            onTap: () => _chooseSingle(i),
            filled: true,
          ),
        ),
      const SizedBox(height: 4),
      _buildOption(
        'Não sei',
        selected: _selected == _dontKnow,
        onTap: () => _chooseSingle(_dontKnow),
        filled: false,
      ),
    ];
  }

  List<Widget> _buildMultiple(PlacementQuestion question) {
    return [
      for (int i = 0; i < question.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildOption(
            question.options[i],
            selected: _marked.contains(i),
            onTap: () => _toggleMarked(i),
            filled: true,
            checkbox: true,
          ),
        ),
      const SizedBox(height: 8),
      GradientActionButton(
        label: 'Confirmar',
        onPressed: _marked.isEmpty || _busy ? null : _confirmMultiple,
        showArrow: true,
      ),
      const SizedBox(height: 12),
      _buildOption(
        'Não sei',
        selected: _selected == _dontKnow,
        onTap: _answerDontKnow,
        filled: false,
      ),
    ];
  }

  List<Widget> _buildOpen(PlacementQuestion question) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _lineColor),
    );

    return [
      TextField(
        controller: _textController,
        style: question.isCode
            ? _codeStyle.copyWith(fontSize: 15)
            : GoogleFonts.poppins(color: Styles.whitePrimary, fontSize: 15),
        cursorColor: Styles.purpleLight,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _confirmOpen(),
        autocorrect: !question.isCode,
        enableSuggestions: !question.isCode,
        decoration: InputDecoration(
          hintText: question.placeholder ?? 'Digite sua resposta',
          hintStyle: GoogleFonts.poppins(color: Styles.graySecondary, fontSize: 14),
          filled: true,
          fillColor: _fieldColor,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: Styles.purpleLight, width: 1.5),
          ),
        ),
      ),
      const SizedBox(height: 16),
      GradientActionButton(
        label: 'Confirmar',
        onPressed: _textController.text.trim().isEmpty || _busy ? null : _confirmOpen,
        showArrow: true,
      ),
      const SizedBox(height: 12),
      _buildOption(
        'Não sei',
        selected: _selected == _dontKnow,
        onTap: _answerDontKnow,
        filled: false,
      ),
    ];
  }

  Widget _buildOption(
    String label, {
    required bool selected,
    required VoidCallback onTap,
    required bool filled,
    bool checkbox = false,
  }) {
    return Semantics(
      button: !checkbox,
      checked: checkbox ? selected : null,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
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
          child: Row(
            children: [
              if (checkbox) ...[
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 22,
                  color: Styles.whitePrimary,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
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
            ],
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