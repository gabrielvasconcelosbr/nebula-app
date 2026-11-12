import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../styles.dart';
import 'back_icon.dart';

class SoftSkillsTopBar extends StatelessWidget {
  final String title;
  final bool centered;

  const SoftSkillsTopBar({
    super.key,
    required this.title,
    this.centered = false,
  });

  TextStyle get _style {
    return GoogleFonts.poppins(
      color: Styles.whitePrimary,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const BackIcon(size: 20),
      tooltip: 'Voltar',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (centered) {
      return SizedBox(
        height: 48,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 72),
              child: Text(
                title,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: _style,
              ),
            ),
            Positioned(
              left: 16,
              top: 0,
              bottom: 0,
              child: Center(child: _buildBackButton(context)),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          const SizedBox(width: 16),
          _buildBackButton(context),
          const SizedBox(width: 30),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _style,
            ),
          ),
        ],
      ),
    );
  }
}