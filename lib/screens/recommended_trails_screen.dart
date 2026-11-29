import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/soft_skills_data.dart';
import '../data/trails_data.dart';
import '../models/resume_profile.dart';
import '../models/soft_skill.dart';
import '../services/resume_profile_storage.dart';
import '../services/soft_skill_store.dart';
import '../services/start_flow.dart';
import '../services/trail_progress_store.dart';
import '../services/trail_recommender.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/level_picker_sheet.dart';
import '../widgets/onboarding_step_bar.dart';
import '../widgets/trail_widgets.dart';
import '../models/trail.dart';
import '../services/trail_start.dart';
import 'home_screen.dart';
import 'trail_detail_screen.dart';

class RecommendedTrailsScreen extends StatefulWidget {
  final ResumeProfile profile;

  const RecommendedTrailsScreen({super.key, required this.profile});

  @override
  State<RecommendedTrailsScreen> createState() => _RecommendedTrailsScreenState();
}

class _RecommendedTrailsScreenState extends State<RecommendedTrailsScreen> {
  static const String _startAsset = 'assets/img/travel-illustration.png';
  static const int _shortLimitMinutes = 35;
  static const double _illustrationScale = 0.8;
  static const Color _cardColor = Color(0xFF252527);
  static const Color _lineColor = Color(0xFF3C3C44);
  static const Color _highlightCard = Color(0xFF292D46);
  static const Color _highlightBorder = Color(0xFF6F78B9);
  static const Color _chipBackground = Color(0xFF292E44);
  static const List<String> _tabs = ['Trilha principal', 'Cursos rápidos', 'Revisão'];

  late final List<TrailMatch> _matches;
  late final List<String> _focusAreas;
  late SkillLevel _level;
  final Set<String> _expandedCards = {};
  int _tab = 0;
  bool _shortOnly = false;
  bool _interestsOnly = false;
  bool _finishing = false;

  bool get _generic => widget.profile.isGeneric;

  ResumeProfile get _confirmed {
    return widget.profile.copyWith(level: _level, focusAreas: _focusAreas);
  }

  @override
  void initState() {
    super.initState();
    _level = widget.profile.level;
    _matches = recommendTrails(widget.profile, trails);
    _focusAreas = _generic ? const [] : focusAreasFor(widget.profile, _matches);
    TrailProgressStore.instance.ensureLoaded();
    SoftSkillStore.instance.ensureLoaded();

    if (!_generic) _persist();
  }

  Future<bool> _persist() async {
    try {
      await ResumeProfileStorage.save(_confirmed);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _changeLevel() async {
    final chosen = await showLevelPicker(context, _level);

    if (chosen == null || chosen == _level) return;

    setState(() => _level = chosen);

    if (!_generic) _persist();
  }

  Future<void> _finish() async {
    if (_finishing) return;

    setState(() => _finishing = true);

    final saved = await _persist();

    if (!mounted) return;

    if (!saved) {
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar seu perfil. Tente novamente.')),
        );
      return;
    }

    await StartFlow.go(context);
  }

  Future<void> _startTrail(Trail trail) async {
    if (_finishing) return;

    setState(() => _finishing = true);

    final saved = await _persist();

    if (!mounted) return;

    if (!saved) {
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar seu perfil. Tente novamente.')),
        );
      return;
    }

    final store = TrailProgressStore.instance;
    await store.ensureLoaded();

    // Só pula aulas numa trilha que a pessoa ainda não começou.
    if (!store.isStarted(trail.id)) {
      final start = const TrailStartCalculator()
          .startFor(trail, _confirmed, level: _level);
      await store.skipFirstLessons(trail, start.lessonIndex);
    }

    if (!mounted) return;

    // A Home fica "por baixo": o botão voltar da trilha leva para a Home.
    final navigator = Navigator.of(context);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
    navigator.push(
      MaterialPageRoute(builder: (context) => TrailDetailScreen(trail: trail)),
    );
  }

  void _toggleCard(String id) {
    setState(() {
      if (!_expandedCards.remove(id)) _expandedCards.add(id);
    });
  }

  String get _subtitle {
    if (_generic) return 'Uma sugestão geral para você começar.';

    final top = _matches.isEmpty ? null : _matches.first;

    if (top == null || top.score == 0) return 'Seu próximo passo na tecnologia.';

    return 'Seu próximo passo em ${top.trail.title}.';
  }

  String _plural(int count, String one, String many) => '$count ${count == 1 ? one : many}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                          if (Navigator.canPop(context))
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const BackIcon(size: 20),
                              tooltip: 'Voltar',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const OnboardingStepBar(step: 3, label: 'Etapa 3 de 3 · Trilhas Recomendadas'),
                    const SizedBox(height: 18),
                    _buildHeader(),
                    const SizedBox(height: 18),
                    if (_generic) _buildGenericNotice() else _buildProfileCard(),
                    const SizedBox(height: 22),
                    _buildFilters(),
                    const SizedBox(height: 18),
                    _buildTabs(),
                    const SizedBox(height: 22),
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        TrailProgressStore.instance,
                        SoftSkillStore.instance,
                      ]),
                      builder: (context, child) => _buildList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: GradientActionButton(
                label: 'Ir para o início',
                onPressed: _finishing ? null : _finish,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trilhas recomendadas',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 24,
              fontWeight: FontWeight.w300,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _subtitle,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 14,
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    final lines = focusLines(_focusAreas);
    final competencies = widget.profile.highlighted;
    final bodyStyle = GoogleFonts.poppins(
      color: Styles.graySecondary,
      fontSize: 12,
      fontWeight: FontWeight.w300,
      height: 1.65,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _highlightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _highlightBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Styles.purpleLight, Styles.purplePrimary],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _startAsset,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.flag_rounded, size: 26, color: Colors.white);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Seu ponto de partida',
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            lines.isEmpty
                ? 'Com base no seu currículo, vamos começar pelos fundamentos da trilha mais indicada para você.'
                : 'Com base no seu currículo, identificamos que seu próximo passo deve focar em:',
            style: bodyStyle,
          ),
          for (final line in lines) Text('• $line', style: bodyStyle),
          if (competencies.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Principais competências identificadas',
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in competencies)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _chipBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _highlightBorder),
                    ),
                    child: Text(
                      skill.name,
                      style: GoogleFonts.poppins(
                        color: Styles.purpleLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Container(height: 1, color: _highlightBorder.withValues(alpha: 0.4)),
          Semantics(
            button: true,
            label: 'Seu nível: ${_level.label}. Toque para editar',
            excludeSemantics: true,
            onTap: _changeLevel,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _changeLevel,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 0, 2),
                child: Row(
                  children: [
                    Text(
                      'Seu nível',
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _level.label,
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Editar',
                      style: GoogleFonts.poppins(
                        color: Styles.purpleLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Styles.purpleLight),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenericNotice() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _lineColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Styles.purpleLight),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Não conseguimos analisar seu currículo agora. Mostramos uma sugestão geral, e você pode personalizar depois.',
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 12,
                fontWeight: FontWeight.w300,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          _buildFilterChip(
            'Duração <${_shortLimitMinutes}min',
            _shortOnly,
            () => setState(() => _shortOnly = !_shortOnly),
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            'Seus interesses',
            _interestsOnly,
            () => setState(() => _interestsOnly = !_interestsOnly),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected, VoidCallback onTap) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _highlightCard : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? _highlightBorder : _lineColor, width: 1.2),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: selected ? Styles.purpleLight : Styles.whitePrimary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          for (int i = 0; i < _tabs.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == _tab,
                label: _tabs[i],
                excludeSemantics: true,
                onTap: () => setState(() => _tab = i),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _tab = i),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          _tabs[i],
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: i == _tab ? Styles.purpleLight : Styles.graySecondary,
                            fontSize: 12,
                            fontWeight: i == _tab ? FontWeight.w500 : FontWeight.w400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 2,
                        margin: EdgeInsets.only(right: i == _tabs.length - 1 ? 0 : 6),
                        color: i == _tab ? Styles.purpleLight : _lineColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_tab == 2) {
      return _buildEmpty(
        'Em breve',
        'Aqui vão aparecer revisões rápidas dos fundamentos das suas trilhas.',
      );
    }

    final cards = _tab == 0 ? _trailCards() : _softSkillCards();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _tab == 0 ? 'Para evoluir com confiança' : 'Para praticar em poucos minutos',
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                _plural(cards.length, 'recomendação', 'recomendações'),
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (cards.isEmpty)
          _buildEmpty(
            'Nada por aqui com esses filtros',
            'Desligue um filtro para ver mais opções.',
          )
        else
          ...cards,
      ],
    );
  }

  List<Widget> _trailCards() {
    final cards = <Widget>[];

    for (int i = 0; i < _matches.length; i++) {
      final match = _matches[i];
      final minutes = durationMinutes(match.trail.duration);

      if (_shortOnly && (minutes == null || minutes >= _shortLimitMinutes)) continue;
      if (_interestsOnly && match.score == 0) continue;

      cards.add(_buildTrailCard(match, featured: i == 0 && match.score > 0));
    }

    return cards;
  }

  List<Widget> _softSkillCards() {
    final cards = <Widget>[];

    for (final item in softSkills) {
      if (_shortOnly && item.totalSeconds >= _shortLimitMinutes * 60) continue;
      if (_interestsOnly && !SoftSkillStore.instance.isFavorite(item.id)) continue;

      cards.add(_buildSoftSkillCard(item));
    }

    return cards;
  }

  Widget _cardShell({
    required bool featured,
    required bool expanded,
    required VoidCallback onTap,
    required String semanticsLabel,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      child: Semantics(
        button: true,
        label: '$semanticsLabel. Toque para ${expanded ? 'recolher' : 'ver mais'}',
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: featured ? _highlightCard : _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: featured ? _highlightBorder : _lineColor, width: 1.2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chevron(bool expanded) {
    return AnimatedRotation(
      turns: expanded ? 0.5 : 0,
      duration: const Duration(milliseconds: 200),
      child: Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: Styles.graySecondary),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Styles.graySecondary),
        const SizedBox(width: 5),
        Text(
          text,
          style: GoogleFonts.poppins(
            color: Styles.graySecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }

  Widget _description(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: Styles.graySecondary,
          fontSize: 12,
          fontWeight: FontWeight.w300,
          height: 1.65,
        ),
      ),
    );
  }

  Widget _progressRow(double progress) {
    final percent = (progress * 100).round();

    return Column(
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                'Continuar de onde parou',
                style: GoogleFonts.poppins(
                  color: Styles.purpleLight,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Text(
              '$percent%',
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                Container(color: _lineColor),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0).toDouble(),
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
      ],
    );
  }

  Widget _buildTrailCard(TrailMatch match, {required bool featured}) {
    final trail = match.trail;
    final store = TrailProgressStore.instance;
    final started = store.isStarted(trail.id) && !store.isCompleted(trail);
    final lessons = _plural(trail.lessons.length, 'aula', 'aulas');
    final expanded = _expandedCards.contains('trail:${trail.id}');

    return _cardShell(
      featured: featured,
      expanded: expanded,
      semanticsLabel: '${trail.title}. ${trail.subtitle}. ${trail.duration}, $lessons',
      onTap: () => _toggleCard('trail:${trail.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TrailImage(trail: trail, width: 52, height: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trail.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trail.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              _chevron(expanded),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (featured)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF32385E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Recomendada',
                    style: GoogleFonts.poppins(
                      color: Styles.purpleLight,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              _meta(Icons.schedule, trail.duration),
              _meta(Icons.play_lesson_outlined, lessons),
            ],
          ),
          if (match.matchedSkills.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Combina com: ${match.matchedSkills.take(3).join(', ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 11,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
          if (expanded) ...[
            _description(trail.description),
            const SizedBox(height: 14),
            _startButton(trail),
          ],
          if (started) _progressRow(store.progress(trail)),
        ],
      ),
    );
  }

    Widget _startButton(Trail trail) {
    final started = TrailProgressStore.instance.isStarted(trail.id);
    final start = const TrailStartCalculator()
        .startFor(trail, _confirmed, level: _level);

    final String label;
    if (started) {
      label = 'Continuar trilha';
    } else if (start.skipsLessons) {
      label = 'Começar pela aula ${start.lessonNumber}';
    } else {
      label = 'Começar esta trilha';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!started && start.skipsLessons)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Pelo seu perfil, as ${start.lessonIndex} primeiras aulas serão '
              'marcadas como concluídas. Você pode desmarcar qualquer uma.',
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 11,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: GradientActionButton(
            label: label,
            onPressed: _finishing ? null : () => _startTrail(trail),
            showArrow: true,
          ),
        ),
      ],
    );
  }

  Widget _buildSoftSkillCard(SoftSkill item) {
    final store = SoftSkillStore.instance;
    final started = store.isStarted(item.id) && !store.isCompleted(item);
    final modules = _plural(item.modules.length, 'módulo', 'módulos');
    final expanded = _expandedCards.contains('soft:${item.id}');

    return _cardShell(
      featured: false,
      expanded: expanded,
      semanticsLabel: '${item.title}. ${item.durationLabel}, $modules',
      onTap: () => _toggleCard('soft:${item.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Styles.purpleLight, Styles.purplePrimary],
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Transform.scale(
                    scale: _illustrationScale,
                    child: Image.asset(
                      item.cardAsset,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(item.icon, size: 26, color: Colors.white);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              _chevron(expanded),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _meta(Icons.schedule, item.durationLabel),
              _meta(Icons.play_lesson_outlined, modules),
            ],
          ),
          if (expanded) _description(item.description),
          if (started) _progressRow(store.progress(item)),
        ],
      ),
    );
  }

  Widget _buildEmpty(String title, String message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _lineColor, width: 1.2),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w300,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}