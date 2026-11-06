import 'package:flutter/material.dart';
import '../styles.dart';
import 'asset_icon.dart';

class BackIcon extends StatelessWidget {
  final double size;
  final Color color;

  const BackIcon({
    super.key,
    this.size = 20,
    this.color = Styles.whitePrimary,
  });

  static const String assetPath = 'assets/img/arrow-icon.png';
  static const bool pointsRight = false;
  static const double visibleScale = 1.1;

  @override
  Widget build(BuildContext context) {
    final visible = size * visibleScale;

    return AssetIcon(
      asset: assetPath,
      size: visible,
      color: color,
      flipX: pointsRight,
      fallback: Icon(
        Icons.arrow_back_ios_new_rounded,
        size: visible,
        color: color,
      ),
    );
  }
}