import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/resume_profile.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';
import '../widgets/gradient_action_button.dart';
import '../widgets/onboarding_step_bar.dart';
import '../widgets/skill_row.dart';
import 'recommended_trails_screen.dart';

class ResumeSkillsScreen extends StatefulWidget {
  final ResumeProfile profile;

  const ResumeSkillsScreen({super.key, required this.profile});

  @override
  State<ResumeSkillsScreen> createState() => _ResumeSkillsScreenState();
}

class _ResumeSkillsScreenState extends State<ResumeSkillsScreen> {
  static const Color _cardColor = Color(0xFF252527);
  static const Color _lineColor = Color(0xFF3C3C44);
  static const Color _highlightCard = Color(0xFF292D46);
  static const Color _highlightBorder = Color(0xFF6F78B9);
  static const Color _star = Color(0xFFF5B700);

  late ResumeProfile _profile;
  late final Set<SkillCategory> _expanded;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;

    final groups = _profile.byCategory;

    _expanded = {
      if (groups.isNotEmpty) groups.keys.first,
      for (final entry in groups.entries)
        if (entry.value.any((skill) => skill.highlighted)) entry.key,
    };
  }

  void _toggleHighlight(ResumeSkill skill) {
    if (!skill.highlighted && !_profile.canHighlightMore) {
      _showMessage('Você pode destacar no máximo ${ResumeProfile.maxHighlights} habilidades.');
      return;
    }

    setState(() => _profile = _profile.toggleHighlight(skill));
  }

  void _setLevel(ResumeSkill skill, int level) {
    setState(() => _profile = _profile.setProficiency(skill, level));
  }

  void _remove(ResumeSkill skill) {
    setState(() => _profile = _profile.removeSkill(skill));
  }

  void _toggleGroup(SkillCategory category) {
    setState(() {
      if (!_expanded.remove(category)) _expanded.add(category);
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addSkill() async {
    final result = await showModalBottomSheet<({String name, SkillCategory category})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Styles.bgGray,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _AddSkillSheet(profile: _profile),
    );

    if (result == null) return;

    setState(() {
      _profile = _profile.addSkill(result.name, result.category);
      _expanded.add(result.category);
    });
  }

  void _continue() {
    if (!_profile.canContinue) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RecommendedTrailsScreen(profile: _profile)),
    );
  }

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
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const BackIcon(size: 20),
                            tooltip: 'Voltar',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const OnboardingStepBar(step: 2, label: 'Etapa 2 de 3 · Análise de Perfil'),
                    const SizedBox(height: 18),
                    _buildHeader(),
                    const SizedBox(height: 18),
                    _buildHighlightBar(),
                    const SizedBox(height: 10),
                    _buildAddButton(),
                    const SizedBox(height: 12),
                    _buildHint(),
                    const SizedBox(height: 8),
                    _buildGroups(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _buildBottom(),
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
            'Revise suas habilidades',
            style: GoogleFonts.poppins(
              color: Styles.whitePrimary,
              fontSize: 24,
              fontWeight: FontWeight.w300,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Ajuste o domínio de cada habilidade e destaque de ${ResumeProfile.minHighlights} a ${ResumeProfile.maxHighlights} delas com a estrela.',
            style: GoogleFonts.poppins(
              color: Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w300,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightBar() {
    final count = _profile.highlightedCount;

    return Semantics(
      label: '$count de ${ResumeProfile.maxHighlights} habilidades destacadas',
      excludeSemantics: true,
      child: Container(
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: _highlightCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _highlightBorder, width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.star_rounded, size: 20, color: _star),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Destacadas',
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '$count de ${ResumeProfile.maxHighlights}',
              style: GoogleFonts.poppins(
                color: Styles.purpleLight,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Semantics(
        button: true,
        label: 'Adicionar habilidade',
        excludeSemantics: true,
        onTap: _addSkill,
        child: Material(
          color: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _lineColor),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _addSkill,
            child: SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(Icons.add, size: 22, color: Styles.purpleLight),
                    const SizedBox(width: 12),
                    Text(
                      'Adicionar habilidade',
                      style: GoogleFonts.poppins(
                        color: Styles.purpleLight,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHint() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        'Use o × para remover uma sugestão.',
        style: GoogleFonts.poppins(
          color: Styles.graySecondary,
          fontSize: 11,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }

  Widget _buildGroups() {
    final groups = _profile.byCategory.entries.toList();

    if (groups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Text(
          'Nenhuma habilidade por aqui. Toque em “Adicionar habilidade” para incluir as suas.',
          style: GoogleFonts.poppins(
            color: Styles.graySecondary,
            fontSize: 12,
            fontWeight: FontWeight.w300,
            height: 1.6,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in groups) ...[
          _buildGroupHeader(entry.key, entry.value),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                if (_expanded.contains(entry.key))
                  for (final skill in entry.value)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                      child: SkillRow(
                        key: ValueKey(skill.key),
                        skill: skill,
                        onLevelChanged: (level) => _setLevel(skill, level),
                        onToggleHighlight: () => _toggleHighlight(skill),
                        onRemove: () => _remove(skill),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGroupHeader(SkillCategory category, List<ResumeSkill> items) {
    final open = _expanded.contains(category);
    final starred = items.where((skill) => skill.highlighted).length;
    final count = items.length;

    return Semantics(
      button: true,
      label: '${category.label}, ${count == 1 ? '1 habilidade' : '$count habilidades'}, ${open ? 'aberto' : 'fechado'}',
      excludeSemantics: true,
      onTap: () => _toggleGroup(category),
      child: InkWell(
        onTap: () => _toggleGroup(category),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 10),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '· $count',
                      style: GoogleFonts.poppins(
                        color: Styles.graySecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    if (!open && starred > 0) ...[
                      const SizedBox(width: 10),
                      const Icon(Icons.star_rounded, size: 14, color: _star),
                      const SizedBox(width: 2),
                      Text(
                        '$starred',
                        style: GoogleFonts.poppins(
                          color: _star,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.keyboard_arrow_down_rounded, size: 22, color: Styles.graySecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottom() {
    final String caption;

    if (_profile.skills.isEmpty) {
      caption = 'Adicione ao menos uma habilidade para continuar.';
    } else if (!_profile.canContinue) {
      final missing = _profile.requiredHighlights - _profile.highlightedCount;
      caption = missing > 0
          ? 'Destaque mais $missing ${missing == 1 ? 'habilidade' : 'habilidades'} para continuar.'
          : 'Destaque no máximo ${ResumeProfile.maxHighlights} habilidades.';
    } else {
      caption = 'Tudo certo? Vamos ver suas trilhas.';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            caption,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: _profile.canContinue ? Styles.whitePrimary : Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 12),
          GradientActionButton(
            label: 'Ver trilhas recomendadas',
            onPressed: _profile.canContinue ? _continue : null,
          ),
        ],
      ),
    );
  }
}

class _AddSkillSheet extends StatefulWidget {
  final ResumeProfile profile;

  const _AddSkillSheet({required this.profile});

  @override
  State<_AddSkillSheet> createState() => _AddSkillSheetState();
}

class _AddSkillSheetState extends State<_AddSkillSheet> {
  static const int _maxLength = 40;

  final TextEditingController _controller = TextEditingController();
  SkillCategory _category = SkillCategory.technical;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _name => _controller.text.trim();

  bool get _duplicate => _name.isNotEmpty && widget.profile.hasSkill(_name);

  bool get _canAdd => _name.isNotEmpty && !_duplicate;

  void _submit() {
    if (!_canAdd) return;

    Navigator.pop(context, (name: _name, category: _category));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adicionar habilidade',
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: _maxLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                style: GoogleFonts.poppins(
                  color: Styles.whitePrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  hintText: 'Ex.: Flutter, Git, Scrum',
                  hintStyle: GoogleFonts.poppins(
                    color: Styles.graySecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                  ),
                  errorText: _duplicate ? 'Essa habilidade já está na lista.' : null,
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFF252527),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Categoria',
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in SkillCategory.values) _buildCategoryChip(category),
                ],
              ),
              const SizedBox(height: 22),
              GradientActionButton(
                label: 'Adicionar',
                showArrow: false,
                onPressed: _canAdd ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(SkillCategory category) {
    final selected = category == _category;

    return Semantics(
      button: true,
      selected: selected,
      label: category.label,
      excludeSemantics: true,
      onTap: () => setState(() => _category = category),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _category = category),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF292D46) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? const Color(0xFF6F78B9) : const Color(0xFF3C3C44),
            ),
          ),
          child: Text(
            category.label,
            style: GoogleFonts.poppins(
              color: selected ? Styles.purpleLight : Styles.graySecondary,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
