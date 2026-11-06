import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../styles.dart';
import '../widgets/back_icon.dart';

class PhotoCropScreen extends StatefulWidget {
  final String imagePath;

  const PhotoCropScreen({super.key, required this.imagePath});

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  static const double _outputSize = 640;

  final GlobalKey _captureKey = GlobalKey();
  bool _isSaving = false;

  Future<void> _confirm() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      await WidgetsBinding.instance.endOfFrame;

      final boundary =
          _captureKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final image = await boundary.toImage(
        pixelRatio: _outputSize / boundary.size.width,
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

      if (bytes == null) throw Exception('Falha ao gerar a imagem');

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes.buffer.asUint8List());

      if (!mounted) return;
      Navigator.pop(context, XFile(file.path));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível recortar a foto.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final side = math.min(MediaQuery.of(context).size.width - 48, 340.0);

    return Scaffold(
      backgroundColor: Styles.bgBlack,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
              child: SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed:
                            _isSaving ? null : () => Navigator.pop(context),
                        icon: const BackIcon(size: 20),
                        tooltip: 'Cancelar',
                      ),
                    ),
                    Text(
                      'Ajustar foto',
                      style: GoogleFonts.poppins(
                        color: Styles.whitePrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: side,
              height: side,
              child: Stack(
                children: [
                  RepaintBoundary(
                    key: _captureKey,
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      child: SizedBox(
                        width: side,
                        height: side,
                        child: Image.file(
                          File(widget.imagePath),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(
                      size: Size(side, side),
                      painter: _CircleMaskPainter(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Arraste para posicionar e use dois dedos para ampliar',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Styles.graySecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildConfirmButton(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Styles.purplePrimary, Styles.purpleSecondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isSaving ? null : _confirm,
          child: Center(
            child: _isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Usar foto',
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CircleMaskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final mask = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      Path()..addOval(rect),
    );

    canvas.drawPath(
      mask,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    canvas.drawOval(
      rect.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}