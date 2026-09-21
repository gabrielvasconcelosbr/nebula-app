import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import '../models/quiz_models.dart';
import '../data/quiz_questions.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import 'home_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final PageController _pageController = PageController();
  final QuizScoreTracker _scoreTracker = QuizScoreTracker();
  int _currentIndex = 0;
  String? _selectedLabel;
  bool _isSubmitting = false;

  void _selectOption(QuizOption option) async {
    if (_isSubmitting) return;

    setState(() => _selectedLabel = option.label);

    final currentQuestion = quizQuestions[_currentIndex];
    _scoreTracker.addOption(currentQuestion, option);

    await Future.delayed(const Duration(milliseconds: 200));

    if (_currentIndex < quizQuestions.length - 1) {
      setState(() => _selectedLabel = null);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      setState(() => _isSubmitting = true);

      try {
        final token = await AuthStorage.getToken();
        await ApiService.submitQuizResult(
          userToken: token ?? '',
          scoreTracker: _scoreTracker,
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } catch (e) {
        setState(() => _isSubmitting = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erro ao enviar respostas. Tente novamente.')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            _buildProgressIndicator(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: quizQuestions.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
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

  Widget _buildQuestionPage(QuizQuestion question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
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
                errorBuilder: (_, __, ___) => Container(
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
          ...question.options.map((option) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildOptionButton(option),
              )),
        ],
      ),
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