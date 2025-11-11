import 'package:flutter/material.dart';

class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final scanArea = MediaQuery.of(context).size.width * 0.7; // 70% lebar layar
    final cutOutSize = Size(scanArea, scanArea);

    return CustomPaint(
      size: MediaQuery.of(context).size,
      painter: _OverlayPainter(cutOutSize: cutOutSize),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final Size cutOutSize;

  _OverlayPainter({required this.cutOutSize});

  @override
  void paint(Canvas canvas, Size size) {
    final double cutWidth = cutOutSize.width;
    final double cutHeight = cutOutSize.height;
    
    // Hitung posisi tengah
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double top = centerY - (cutHeight / 2);
    final double left = centerX - (cutWidth / 2);
    final double right = centerX + (cutWidth / 2);
    final double bottom = centerY + (cutHeight / 2);

    final backgroundPaint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    final cornerPaint = Paint()
      ..color = Theme.of(canvas.owner.context).colorScheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    const cornerLength = 20.0;
    
    // Path untuk latar belakang gelap (dengan lubang di tengah)
    final bgPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
      Path()..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, cutWidth, cutHeight),
          const Radius.circular(12),
        )),
    );
    canvas.drawPath(bgPath, backgroundPaint);

    // Gambar border putih tipis di sekitar lubang
    canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, cutWidth, cutHeight),
          const Radius.circular(12),
        ),
        borderPaint);
        
    // Gambar 4 sudut (bidik)
    // Top-Left
    canvas.drawPath(
        Path()
          ..moveTo(left, top + cornerLength)
          ..lineTo(left, top)
          ..lineTo(left + cornerLength, top),
        cornerPaint);
    // Top-Right
    canvas.drawPath(
        Path()
          ..moveTo(right - cornerLength, top)
          ..lineTo(right, top)
          ..lineTo(right, top + cornerLength),
        cornerPaint);
    // Bottom-Left
    canvas.drawPath(
        Path()
          ..moveTo(left, bottom - cornerLength)
          ..lineTo(left, bottom)
          ..lineTo(left + cornerLength, bottom),
        cornerPaint);
    // Bottom-Right
    canvas.drawPath(
        Path()
          ..moveTo(right - cornerLength, bottom)
          ..lineTo(right, bottom)
          ..lineTo(right, bottom - cornerLength),
        cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}