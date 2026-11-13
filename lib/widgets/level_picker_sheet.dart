import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/resume_profile.dart';
import '../styles.dart';

Future<SkillLevel?> showLevelPicker(BuildContext context, SkillLevel current) {
  return showModalBottomSheet<SkillLevel>(
    context: context,
    backgroundColor: Styles.bgGray,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => LevelPickerSheet(current: current),
  );
}

class LevelPickerSheet extends StatelessWidget {
  final SkillLevel current;

  const LevelPickerSheet({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seu nível',
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            for (final level in SkillLevel.values)
              Semantics(
                button: true,
                selected: level == current,
                label: '${level.label}. ${level.description}',
                excludeSemantics: true,
                onTap: () => Navigator.pop(context, level),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pop(context, level),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                level.label,
                                style: GoogleFonts.poppins(
                                  color: Styles.whitePrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                level.description,
                                style: GoogleFonts.poppins(
                                  color: Styles.graySecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (level == current)
                          Icon(Icons.check_circle, size: 22, color: Styles.purpleLight),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
