import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/resume_profile.dart';
import '../styles.dart';

class SkillRow extends StatelessWidget {
  static const Color _normalBackground = Color(0xFF252527);
  static const Color _normalBorder = Color(0xFF3C3C44);
  static const Color _highlightBackground = Color(0xFF292D46);
  static const Color _highlightBorder = Color(0xFF6F78B9);
  static const Color _star = Color(0xFFF5B700);
  static const Color _segment = Color(0xFF2F2F32);

  final ResumeSkill skill;
  final ValueChanged<int> onLevelChanged;
  final VoidCallback onToggleHighlight;
  final VoidCallback onRemove;

  const SkillRow({
    super.key,
    required this.skill,
    required this.onLevelChanged,
    required this.onToggleHighlight,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final highlighted = skill.highlighted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 12),
      decoration: BoxDecoration(
        color: highlighted ? _highlightBackground : _normalBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? _highlightBorder : _normalBorder,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                toggled: highlighted,
                label: highlighted
                    ? 'Remover destaque de ${skill.name}'
                    : 'Destacar ${skill.name}',
                excludeSemantics: true,
                onTap: onToggleHighlight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggleHighlight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      highlighted ? Icons.star_rounded : Icons.star_border_rounded,
                      size: 22,
                      color: highlighted ? _star : Styles.graySecondary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  skill.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: highlighted ? Styles.purpleLight : Styles.whitePrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'Remover ${skill.name}',
                excludeSemantics: true,
                onTap: onRemove,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRemove,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.close_rounded, size: 18, color: Styles.graySecondary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (int i = 0; i < proficiencyLabels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: _buildSegment(i + 1)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(int level) {
    final selected = skill.proficiency == level;
    final label = proficiencyLabel(level);

    return Semantics(
      button: true,
      selected: selected,
      label: '${skill.name}, nível $label',
      excludeSemantics: true,
      onTap: () => onLevelChanged(level),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onLevelChanged(level),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Styles.purplePrimary : _segment,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: GoogleFonts.poppins(
              color: selected ? Colors.white : Styles.graySecondary,
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
