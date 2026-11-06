import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _TrimmedImage {
  final ui.Image image;
  final Rect source;

  const _TrimmedImage(this.image, this.source);
}

class AssetIcon extends StatefulWidget {
  final String asset;
  final double size;
  final double? boxSize;
  final Color color;
  final bool flipX;
  final Widget? fallback;

  const AssetIcon({
    super.key,
    required this.asset,
    required this.size,
    required this.color,
    this.boxSize,
    this.flipX = false,
    this.fallback,
  });

  @override
  State<AssetIcon> createState() => _AssetIconState();
}

class _AssetIconState extends State<AssetIcon> {
  static final Map<String, Future<_TrimmedImage?>> _futures = {};
  static final Map<String, _TrimmedImage> _resolved = {};

  late Future<_TrimmedImage?> _future;

  static Future<_TrimmedImage?> _load(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (bytes == null) return null;

      int minX = image.width;
      int minY = image.height;
      int maxX = -1;
      int maxY = -1;

      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final alpha = bytes.getUint8((y * image.width + x) * 4 + 3);
          if (alpha > 20) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }

      final Rect source = (maxX < minX || maxY < minY)
          ? Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble())
          : Rect.fromLTRB(
              minX.toDouble(),
              minY.toDouble(),
              (maxX + 1).toDouble(),
              (maxY + 1).toDouble(),
            );

      final result = _TrimmedImage(image, source);
      _resolved[asset] = result;
      return result;
    } catch (error) {
      debugPrint('AssetIcon: não foi possível carregar $asset -> $error');
      return null;
    }
  }

  Future<_TrimmedImage?> _futureFor(String asset) {
    return _futures.putIfAbsent(asset, () => _load(asset));
  }

  @override
  void initState() {
    super.initState();
    _future = _futureFor(widget.asset);
  }

  @override
  void didUpdateWidget(covariant AssetIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) {
      _future = _futureFor(widget.asset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.boxSize ?? widget.size;

    return SizedBox(
      width: box,
      height: box,
      child: FutureBuilder<_TrimmedImage?>(
        future: _future,
        initialData: _resolved[widget.asset],
        builder: (context, snapshot) {
          final trimmed = snapshot.data;

          if (trimmed != null) {
            return CustomPaint(
              painter: _TrimmedPainter(
                trimmed: trimmed,
                visibleSize: widget.size,
                color: widget.color,
                flipX: widget.flipX,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.done) {
            return Center(child: widget.fallback);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TrimmedPainter extends CustomPainter {
  final _TrimmedImage trimmed;
  final double visibleSize;
  final Color color;
  final bool flipX;

  _TrimmedPainter({
    required this.trimmed,
    required this.visibleSize,
    required this.color,
    required this.flipX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final src = trimmed.source;
    final scale = math.min(visibleSize / src.width, visibleSize / src.height);
    final width = src.width * scale;
    final height = src.height * scale;

    final dst = Rect.fromLTWH(
      (size.width - width) / 2,
      (size.height - height) / 2,
      width,
      height,
    );

    final paint = Paint()
      ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn)
      ..filterQuality = FilterQuality.high;

    if (flipX) {
      canvas.save();
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    canvas.drawImageRect(trimmed.image, src, dst, paint);

    if (flipX) canvas.restore();
  }

  @override
  bool shouldRepaint(_TrimmedPainter oldDelegate) {
    return oldDelegate.trimmed != trimmed ||
        oldDelegate.visibleSize != visibleSize ||
        oldDelegate.color != color ||
        oldDelegate.flipX != flipX;
  }
}