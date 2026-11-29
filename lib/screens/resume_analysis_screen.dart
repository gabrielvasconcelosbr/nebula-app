import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/picked_resume.dart';
import '../models/resume_profile.dart';
import '../services/resume_analysis_service.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/onboarding_step_bar.dart';
import 'recommended_trails_screen.dart';
import 'resume_skills_screen.dart';
import '../services/analysis_failure.dart';
import 'package:flutter/foundation.dart';

enum _Phase { running, done, failed }

class ResumeAnalysisScreen extends StatefulWidget {
  final PickedResume file;

  const ResumeAnalysisScreen({super.key, required this.file});

  @override
  State<ResumeAnalysisScreen> createState() => _ResumeAnalysisScreenState();
}

class _ResumeAnalysisScreenState extends State<ResumeAnalysisScreen> {
  static const String _illustrationAsset = 'assets/img/searching-illustration.png';
  static const Duration _timeout = Duration(seconds: 60);
  static const Color _cardColor = Color(0xFF252527);
  static const Color _lineColor = Color(0xFF3C3C44);
  static const Color _iconBackground = Color(0xFF2D2C32);
  static const Color _doneBackground = Color(0xFF32385E);

  static const List<String> _stepTitles = [
    'Preparar o arquivo',
    'Ler experiências e competências',
    'Preparar sugestão de nível',
  ];

  StreamSubscription<AnalysisUpdate>? _subscription;
  Timer? _deadline;
  _Phase _phase = _Phase.running;
  double _progress = 0;
  int _step = 0;
  ResumeProfile? _profile;
  AnalysisFailure? _failure;

  bool get _canRetry => _failure?.canRetry ?? true;

  @override
  void initState() {
    super.initState();
    _begin();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _begin() {
    _stop();

    _phase = _Phase.running;
    _progress = 0;
    _step = 0;
    _profile = null;
    _failure = null;

    _deadline = Timer(_timeout, () {
      if (_phase == _Phase.running) _fail(TimeoutException('análise'));
    });

    _subscription = ResumeAnalysisService.instance.analyze(widget.file).listen(
      _onUpdate,
      onError: (Object error) {
        if (kDebugMode) debugPrint('❌ ANÁLISE FALHOU: $error');
        _fail(error);
      },
    );
  }

  void _retry() {
    setState(_begin);
  }

  void _stop() {
    _subscription?.cancel();
    _subscription = null;
    _deadline?.cancel();
    _deadline = null;
  }

  void _onUpdate(AnalysisUpdate update) {
    if (!mounted) return;

    if (update.isDone) {
      _stop();
      setState(() {
        _phase = _Phase.done;
        _progress = 1;
        _step = 2;
        _profile = update.result;
      });
      return;
    }

    setState(() {
      _progress = update.progress;
      _step = update.stepIndex;
    });
  }

  void _fail(Object error) {
    if (!mounted) return;

    _stop();
    setState(() {
      _phase = _Phase.failed;
      _failure = AnalysisFailure.from(error);
    });
  }

  void _cancel() {
    _stop();
    Navigator.pop(context);
  }

  void _review() {
    final profile = _profile;

    if (profile == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResumeSkillsScreen(profile: profile.withDefaultHighlights()),
      ),
    );
  }

  void _useGeneric() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const RecommendedTrailsScreen(profile: ResumeProfile.generic()),
      ),
    );
  }

  String get _trailing {
    switch (_phase) {
      case _Phase.running:
        return 'Em análise';
      case _Phase.done:
        return 'Concluída';
      case _Phase.failed:
        return 'Interrompida';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            IconButton(
                              onPressed: _cancel,
                              icon: const BackIcon(size: 20),
                              tooltip: 'Cancelar análise',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      OnboardingStepBar(
                        step: 1,
                        label: 'Etapa 1 de 3 · Análise de Perfil',
                        trailing: _trailing,
                      ),
                      const SizedBox(height: 21),
                      Center(child: _buildRing()),
                      const SizedBox(height: 26),
                      _buildTexts(),
                      if (_phase != _Phase.failed) ...[
                        const SizedBox(height: 24),
                        _buildProgress(),
                        const SizedBox(height: 20),
                        _buildSteps(),
                      ],
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: _cancel,
                          child: Text(
                            _phase == _Phase.failed ? 'Voltar' : 'Cancelar análise',
                            style: GoogleFonts.poppins(
                              color: Styles.purpleLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              _buildBottom(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRing() {
    return SizedBox(
      width: 166,
      height: 166,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(166, 166),
            painter: _RingPainter(
              progress: _phase == _Phase.failed ? 0 : _progress,
              trackColor: const Color(0xFF2A292E),
              arcColor: Styles.purpleLight,
            ),
          ),
          SizedBox(
            width: 132,
            height: 132,
            child: Image.asset(
              _illustrationAsset,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.travel_explore, size: 64, color: Styles.purpleLight);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTexts() {
    final failed = _phase == _Phase.failed;
    final title = failed 
      ? (_failure?.title ?? 'Não conseguimos\nler seu currículo')
      : 'Conhecendo sua\ntrajetória…';
    final subtitle = failed
      ? (_failure?.message ?? 'Tente de novo ou continue com uma sugestão geral de trilha.')
      : 'Estamos lendo seu currículo para preparar uma sugestão adequada ao seu nível.';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 24,
              fontWeight: FontWeight.w300,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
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
    );
  }

  Widget _buildProgress() {
    final percent = (_progress * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  _phase == _Phase.done ? 'Documento analisado' : 'Analisando o documento',
                  style: GoogleFonts.poppins(
                    color: Styles.purpleLight,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Semantics(
                label: '$percent por cento',
                excludeSemantics: true,
                child: Text(
                  '$percent%',
                  style: GoogleFonts.poppins(
                    color: Styles.purpleLight,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(color: _lineColor),
                  FractionallySizedBox(
                    widthFactor: _progress.clamp(0.0, 1.0).toDouble(),
                    child: Container(color: const Color(0xFF7484E6)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _stepSubtitle(int index, int state) {
    const done = [
      'Documento pronto para leitura',
      'Experiências e competências lidas',
      'Sugestão de nível pronta',
    ];
    const active = [
      'Preparando o documento',
      'Extração em andamento',
      'Calculando o seu nível',
    ];
    const waiting = [
      'Aguardando o início da análise',
      'Aguardando o documento ficar pronto',
      'Aguardando a leitura do documento',
    ];

    if (state == 2) return done[index];
    if (state == 1) return active[index];

    return waiting[index];
  }

  Widget _buildSteps() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (int i = 0; i < _stepTitles.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 14),
              Container(height: 1, color: _lineColor),
              const SizedBox(height: 14),
            ],
            _buildStepRow(i),
          ],
        ],
      ),
    );
  }

  Widget _buildStepRow(int index) {
    final int state;

    if (_phase == _Phase.done || index < _step) {
      state = 2;
    } else if (index == _step) {
      state = 1;
    } else {
      state = 0;
    }

    final subtitle = _stepSubtitle(index, state);

    return Semantics(
      label: '${_stepTitles[index]}. $subtitle',
      excludeSemantics: true,
      child: Row(
        children: [
          _buildStepIcon(state),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _stepTitles[index],
                  style: GoogleFonts.poppins(
                    color: state == 0 ? Styles.graySecondary : Styles.whitePrimary,
                    fontSize: 12,
                    fontWeight: state == 1 ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIcon(int state) {
    final Widget icon;

    if (state == 2) {
      icon = Icon(Icons.check_rounded, size: 18, color: Styles.purpleLight);
    } else if (state == 1) {
      icon = Icon(Icons.document_scanner_outlined, size: 17, color: Styles.graySecondary);
    } else {
      icon = Icon(Icons.radio_button_unchecked, size: 16, color: Styles.graySecondary);
    }

    return Container(
      width: 33,
      height: 33,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == 2 ? _doneBackground : _iconBackground,
      ),
      child: icon,
    );
  }

  Widget _buildBottom() {
    final VoidCallback? action;
    final String label;
    final bool arrow;

    switch (_phase) {
      case _Phase.running:
        action = null;
        label = 'Revisar minhas habilidades';
        arrow = true;
      case _Phase.done:
        action = _review;
        label = 'Revisar minhas habilidades';
        arrow = true;
      case _Phase.failed:
        action = _canRetry ? _retry : _cancel;
        label = _canRetry ? 'Tentar de novo' : 'Escolher outro arquivo';
        arrow = false;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GradientActionButton(label: label, onPressed: action, showArrow: arrow),
          if (_phase == _Phase.failed) ...[
            const SizedBox(height: 6),
            TextButton(
              onPressed: _useGeneric,
              child: Text(
                'Continuar com uma sugestão geral',
                style: GoogleFonts.poppins(
                  color: Styles.purpleLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color arcColor;

  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.arcColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);

    canvas.drawArc(
      rect,
      0,
      2 * pi,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        trackColor != oldDelegate.trackColor ||
        arcColor != oldDelegate.arcColor;
  }
}
