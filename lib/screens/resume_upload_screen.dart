import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/picked_resume.dart';
import '../services/resume_picker.dart';
import '../services/resume_rules.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/dashed_border.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/onboarding_step_bar.dart';
import 'privacy_policy_screen.dart';
import 'quiz_screen.dart';
import 'resume_analysis_screen.dart';

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  static const String _illustrationAsset = 'assets/img/searching-illustration.png';
  static const Color _cardColor = Color(0xFF252527);
  static const Color _lineColor = Color(0xFF3C3C44);
  static const Color _badgeColor = Color(0xFF292D46);
  static const Color _errorColor = Color(0xFFE5677A);

  PickedResume? _file;
  String? _error;
  bool _consent = false;
  bool _picking = false;

  bool get _canAnalyze => _file != null && _consent;

  Future<void> _pickFile() async {
    if (_picking) return;

    setState(() => _picking = true);

    PickedResume? picked;

    try {
      picked = await ResumePicker.instance.pick();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _picking = false;
        _error = 'Não foi possível abrir o seletor de arquivos. Tente novamente.';
      });
      return;
    }

    if (!mounted) return;

    if (picked == null) {
      setState(() => _picking = false);
      return;
    }

    final problem = validateResumeFile(name: picked.name, sizeBytes: picked.sizeBytes);

    setState(() {
      _picking = false;
      _error = problem == null ? null : resumeErrorMessage(problem);
      if (problem == null) _file = picked;
    });
  }

  void _removeFile() {
    setState(() {
      _file = null;
      _error = null;
    });
  }

  void _showPreviewSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('A prévia ampliada ainda está em desenvolvimento.')),
      );
  }

  void _analyze() {
    final file = _file;

    if (file == null || !_consent) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResumeAnalysisScreen(file: file)),
    );
  }

  void _goToQuiz() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const QuizScreen()),
    );
  }

  void _openPolicy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;

    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildTopBar(),
              const SizedBox(height: 10),
              const OnboardingStepBar(step: 1, label: 'Etapa 1 de 3 · Análise de Perfil'),
              const SizedBox(height: 18),
              _buildHeader(),
              const SizedBox(height: 22),
              _buildDropZone(),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _error!,
                    style: GoogleFonts.poppins(
                      color: _errorColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
              if (file != null) ...[
                const SizedBox(height: 20),
                _buildFileCard(file),
                const SizedBox(height: 18),
                _buildConsent(),
              ],
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GradientActionButton(
                  label: 'Analisar meu Currículo',
                  onPressed: _canAnalyze ? _analyze : null,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: _goToQuiz,
                  child: Text(
                    'Continuar sem currículo (fazer quiz manual)',
                    style: GoogleFonts.poppins(
                      color: Styles.purpleLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          const SizedBox(width: 16),
          if (Navigator.canPop(context))
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const BackIcon(size: 20),
              tooltip: 'Voltar',
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sua próxima etapa\ncomeça aqui.',
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vamos conhecer seu perfil para\nencontrar a trilha certa.',
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    height: 1.55,
                  ),
                ),
              ],
            ),
            Positioned(
              top: 12,
              right: 0,
              child: SizedBox(
                width: 89,
                height: 89,
                child: Image.asset(
                  _illustrationAsset,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.travel_explore, size: 48, color: Styles.purpleLight);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropZone() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Semantics(
        button: true,
        label: 'Toque para carregar o currículo. PDF até 10 MB',
        excludeSemantics: true,
        onTap: _pickFile,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pickFile,
          child: DashedBorder(
            color: Styles.purpleLight.withValues(alpha: 0.7),
            fill: _cardColor,
            child: SizedBox(
              height: 112,
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _picking
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Styles.purpleLight,
                          ),
                        )
                      : Icon(Icons.file_upload_outlined, size: 24, color: Styles.purpleLight),
                  const SizedBox(height: 10),
                  Text(
                    _file == null ? 'Toque para carregar o currículo' : 'Toque para trocar o arquivo',
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PDF · até ${resumeMaxBytes ~/ (1024 * 1024)} MB',
                    style: GoogleFonts.poppins(
                      color: Styles.graySecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileCard(PickedResume file) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _badgeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  file.typeLabel,
                  style: GoogleFonts.poppins(
                    color: Styles.purpleLight,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatFileSize(file.sizeBytes)} · selecionado',
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _removeFile,
                tooltip: 'Remover arquivo',
                icon: Icon(Icons.delete_outline, size: 22, color: Styles.graySecondary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(height: 1, color: _lineColor),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThumbnail(),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Prévia do documento',
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Confira o arquivo antes de iniciar a análise.',
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w300,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _showPreviewSoon,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ampliar prévia',
                            style: GoogleFonts.poppins(
                              color: Styles.purpleLight,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.open_in_new, size: 12, color: Styles.purpleLight),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    Widget line(double width, {double height = 3, Color color = const Color(0xFFB9BEDA)}) {
      return Container(
        width: width,
        height: height,
        margin: const EdgeInsets.only(bottom: 7),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
      );
    }

    return Container(
      width: 86,
      height: 100,
      padding: const EdgeInsets.fromLTRB(9, 12, 9, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line(34, height: 4, color: const Color(0xFF3A3F63)),
          line(52, height: 2.5, color: const Color(0xFF9AA0C4)),
          const SizedBox(height: 4),
          line(64),
          line(64),
          line(46),
          line(58),
        ],
      ),
    );
  }

  Widget _buildConsent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: _consent,
              onChanged: (value) => setState(() => _consent = value ?? false),
              activeColor: Styles.purpleLight,
              checkColor: Styles.bgBlack,
              side: BorderSide(color: Styles.graySecondary, width: 1.4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w300,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(
                    text: 'Autorizo o envio e a análise do meu currículo para personalizar minhas trilhas. Leia a ',
                  ),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: _openPolicy,
                      child: Text(
                        'Política de Privacidade',
                        style: GoogleFonts.poppins(
                          color: Styles.purpleLight,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          decoration: TextDecoration.underline,
                          decorationColor: Styles.purpleLight,
                        ),
                      ),
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
