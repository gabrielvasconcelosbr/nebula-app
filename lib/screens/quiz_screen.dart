import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../models/quiz_models.dart';
import '../data/quiz_questions.dart';
import '../services/quiz_storage.dart';
import 'home_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final PageController _pageController = PageController();
  final List<QuizOption?> _selectedOptions =
      List<QuizOption?>.filled(quizQuestions.length, null);
  int _currentIndex = 0;
  String? _selectedLabel;
  bool _isSelecting = false;
  bool _isSubmitting = false;

  bool get _isBusy => _isSubmitting || _isSelecting;

  void _selectOption(QuizOption option) async {
    if (_isBusy) return;

    setState(() {
      _selectedLabel = option.label;
      _selectedOptions[_currentIndex] = option;
      _isSelecting = true;
    });

    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;

    if (_currentIndex < quizQuestions.length - 1) {
      setState(() => _selectedLabel = null);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    setState(() {
      _isSelecting = false;
      _isSubmitting = true;
    });

    final scoreTracker = QuizScoreTracker();
    for (var index = 0; index < quizQuestions.length; index++) {
      final selectedOption = _selectedOptions[index];
      if (selectedOption != null) {
        scoreTracker.addOption(quizQuestions[index], selectedOption);
      }
    }

    try {
      await QuizStorage.save(QuizResult.fromTracker(scoreTracker));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar suas respostas. Tente novamente.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  void _goToPreviousStep() {
    if (_isBusy) return;

    if (_currentIndex == 0) {
      Navigator.maybePop(context);
      return;
    }

    final previousIndex = _currentIndex - 1;
    setState(() {
      _selectedLabel = _selectedOptions[previousIndex]?.label;
    });
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == 0 && !_isBusy,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goToPreviousStep();
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildBackButton(),
              const SizedBox(height: 12),
              _buildProgressIndicator(),
              const SizedBox(height: 12),
              _buildStepLabels(),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: quizQuestions.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                      _selectedLabel = _selectedOptions[index]?.label;
                      _isSelecting = false;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _buildQuestionPage(quizQuestions[index]);
                  },
                ),
              ),
              if (_isSubmitting)
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(quizQuestions.length, (i) {
          final isActive = i <= _currentIndex;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 4,
              decoration: BoxDecoration(
                color: isActive ? Styles.purplePrimary : Styles.grayDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Visibility(
          visible: _currentIndex > 0,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: IconButton(
            onPressed: _isBusy ? null : _goToPreviousStep,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 32, height: 32),
            alignment: Alignment.centerLeft,
            icon: const BackIcon(size: 18),
            color: Styles.whitePrimary,
            tooltip: 'Voltar',
          ),
        ),
      ),
    );
  }

  Widget _buildStepLabels() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Etapa ${_currentIndex + 1} de ${quizQuestions.length} - Análise de Perfil',
              style: GoogleFonts.poppins(
                color: Styles.purplePrimary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Em análise',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionPage(QuizQuestion question) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 160,
                  height: 140,
                  child: Center(
                    child: Image.asset(
                      question.imagePath,
                      width: 160 * question.imageScale,
                      height: 140 * question.imageScale,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Styles.purplePrimary,
                          borderRadius: BorderRadius.circular(70),
                        ),
                        child: const Icon(Icons.search, color: Colors.white, size: 60),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  question.question,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w300,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 40),
                ...question.options.map(
                  (option) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildOptionButton(option),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOptionButton(QuizOption option) {
    final bool isSelected = _selectedLabel == option.label;

    return GestureDetector(
      onTap: () => _selectOption(option),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [Styles.purplePrimary, Styles.purpleSecondary],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          border: Border.all(
            color: isSelected ? Styles.purpleLight : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            option.label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}