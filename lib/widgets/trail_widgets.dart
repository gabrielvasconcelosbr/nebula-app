import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/trail.dart';
import '../styles.dart';
import 'asset_icon.dart';
import 'planet_icon.dart';

class _TileArt {
  final ui.Image image;
  final Rect icon;
  final Color? background;
  final bool reliable;

  const _TileArt({
    required this.image,
    required this.icon,
    required this.background,
    required this.reliable,
  });
}

class TrailImage extends StatefulWidget {
  final Trail trail;
  final double width;
  final double height;

  const TrailImage({
    super.key,
    required this.trail,
    this.width = 114,
    this.height = 106,
  });

  @override
  State<TrailImage> createState() => _TrailImageState();
}

class _TrailImageState extends State<TrailImage> {
  static final Map<String, Future<_TileArt?>> _futures = {};
  static final Map<String, _TileArt> _resolved = {};

  late Future<_TileArt?> _future;

  static Future<_TileArt?> _futureFor(String asset) {
    return _futures.putIfAbsent(asset, () => _analyse(asset));
  }

  static Future<_TileArt?> _analyse(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (bytes == null) return null;

      final w = image.width;
      final h = image.height;
      final inset = math.max(3, (math.min(w, h) * 0.06).round());
      final step = math.max(1, math.min(w, h) ~/ 300);

      List<int> pixel(int x, int y) {
        final i = (y * w + x) * 4;
        return [
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
          bytes.getUint8(i + 3),
        ];
      }

      final samples = [
        pixel(w ~/ 2, inset),
        pixel(w ~/ 2, h - 1 - inset),
        pixel(inset, h ~/ 2),
        pixel(w - 1 - inset, h ~/ 2),
      ];

      int median(int channel) {
        final values = samples.map((sample) => sample[channel]).toList()
          ..sort();
        return ((values[1] + values[2]) / 2).round();
      }

      final bgR = median(0);
      final bgG = median(1);
      final bgB = median(2);
      final hasBackground = median(3) > 200;

      int minX = w;
      int minY = h;
      int maxX = -1;
      int maxY = -1;

      for (int y = inset; y < h - inset; y += step) {
        for (int x = inset; x < w - inset; x += step) {
          final i = (y * w + x) * 4;

          if (bytes.getUint8(i + 3) < 40) continue;

          if (hasBackground) {
            final distance = (bytes.getUint8(i) - bgR).abs() +
                (bytes.getUint8(i + 1) - bgG).abs() +
                (bytes.getUint8(i + 2) - bgB).abs();

            if (distance <= 60) continue;
          }

          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }

      if (maxX < 0 || maxY < 0) return null;

      final icon = Rect.fromLTRB(
        minX.toDouble(),
        minY.toDouble(),
        (maxX + step).toDouble(),
        (maxY + step).toDouble(),
      );

      final reliable = icon.width < w * 0.9 || icon.height < h * 0.9;

      final art = _TileArt(
        image: image,
        icon: icon,
        background: hasBackground ? Color.fromARGB(255, bgR, bgG, bgB) : null,
        reliable: reliable,
      );

      _resolved[asset] = art;
      return art;
    } catch (error) {
      debugPrint('TrailImage: não foi possível carregar $asset -> $error');
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _future = _futureFor(widget.trail.imageAsset);
  }

  @override
  void didUpdateWidget(covariant TrailImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.trail.imageAsset != widget.trail.imageAsset) {
      _future = _futureFor(widget.trail.imageAsset);
    }
  }

  Widget _fallback() {
    final trail = widget.trail;

    return Container(
      color: trail.color,
      alignment: Alignment.center,
      child: Icon(
        trail.icon,
        size: math.min(widget.width, widget.height) * 0.49,
        color: trail.iconColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trail = widget.trail;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: FutureBuilder<_TileArt?>(
          future: _future,
          initialData: _resolved[trail.imageAsset],
          builder: (context, snapshot) {
            final art = snapshot.data;

            if (art != null) {
              return CustomPaint(
                painter: _TilePainter(
                  art: art,
                  background: art.background ?? trail.color,
                  fractionW: trail.iconFractionW,
                  fractionH: trail.iconFractionH,
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.done) {
              return _fallback();
            }

            return ColoredBox(color: trail.color);
          },
        ),
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  final _TileArt art;
  final Color background;
  final double fractionW;
  final double fractionH;

  _TilePainter({
    required this.art,
    required this.background,
    required this.fractionW,
    required this.fractionH,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    final paint = Paint()..filterQuality = FilterQuality.high;
    final imageWidth = art.image.width.toDouble();
    final imageHeight = art.image.height.toDouble();

    if (!art.reliable) {
      final scale = math.max(size.width / imageWidth, size.height / imageHeight);

      final dest = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: imageWidth * scale,
        height: imageHeight * scale,
      );

      canvas.drawImageRect(
        art.image,
        Rect.fromLTWH(0, 0, imageWidth, imageHeight),
        dest,
        paint,
      );
      return;
    }

    const pad = 2.0;

    final src = Rect.fromLTRB(
      math.max(0, art.icon.left - pad),
      math.max(0, art.icon.top - pad),
      math.min(imageWidth, art.icon.right + pad),
      math.min(imageHeight, art.icon.bottom + pad),
    );

    final scale = math.min(
      size.width * fractionW / art.icon.width,
      size.height * fractionH / art.icon.height,
    );

    final centerInSrc = art.icon.center - src.topLeft;

    final dest = Rect.fromLTWH(
      size.width / 2 - centerInSrc.dx * scale,
      size.height / 2 - centerInSrc.dy * scale,
      src.width * scale,
      src.height * scale,
    );

    canvas.drawImageRect(art.image, src, dest, paint);
  }

  @override
  bool shouldRepaint(_TilePainter oldDelegate) {
    return oldDelegate.art != art ||
        oldDelegate.background != background ||
        oldDelegate.fractionW != fractionW ||
        oldDelegate.fractionH != fractionH;
  }
}

class TrailProgressBar extends StatelessWidget {
  final double progress;
  final double width;
  final double height;
  final Color trackColor;

  const TrailProgressBar({
    super.key,
    required this.progress,
    this.width = 90,
    this.height = 12,
    this.trackColor = Styles.bgBlack,
  });

  static const String _iconAsset = 'assets/img/nebula-planet-icon.png';

  Widget _icon() {
    final size = height - 1;

    return AssetIcon(
      asset: _iconAsset,
      size: size,
      color: Colors.white,
      fallback: PlanetIcon(size: size),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0).toDouble();

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: const Color(0xFF383838), width: 1),
            ),
          ),
          if (target > 0)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: target),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                final fillWidth = math.max(height + 6, width * value);

                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: fillWidth,
                    height: height,
                    padding: const EdgeInsets.only(right: 2),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height / 2),
                      gradient: const LinearGradient(
                        colors: [Styles.purpleLight, Styles.purplePrimary],
                      ),
                    ),
                    child: child,
                  ),
                );
              },
              child: _icon(),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _icon(),
              ),
            ),
        ],
      ),
    );
  }
}