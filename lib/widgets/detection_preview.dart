import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/detection.dart';

class DetectionPreview extends StatelessWidget {
  const DetectionPreview({
    super.key,
    required this.bytes,
    required this.width,
    required this.height,
    required this.detections,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final List<Detection> detections;

  @override
  Widget build(BuildContext context) {
    final ratio = width > 0 && height > 0 ? width / height : 4 / 3;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: ratio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.memory(
              bytes,
              fit: BoxFit.fill,
              errorBuilder: (_, _, _) =>
                  const Center(child: Text('Gambar tidak dapat ditampilkan.')),
            ),
            CustomPaint(
              painter: _DetectionPainter(detections),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetectionPainter extends CustomPainter {
  _DetectionPainter(this.detections);

  final List<Detection> detections;

  @override
  void paint(Canvas canvas, Size size) {
    final border = Paint()
      ..color = const Color(0xFFFFC857)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final fill = Paint()
      ..color = const Color(0xAA176B5B)
      ..style = PaintingStyle.fill;

    for (final detection in detections) {
      final rect = Rect.fromLTRB(
        detection.left * size.width,
        detection.top * size.height,
        detection.right * size.width,
        detection.bottom * size.height,
      );
      canvas.drawRect(rect, border);
      final label = '${detection.label} ${(detection.confidence * 100).toStringAsFixed(0)}%';
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      final labelRect = Rect.fromLTWH(
        rect.left,
        (rect.top - textPainter.height - 8)
            .clamp(0.0, size.height)
            .toDouble(),
        textPainter.width + 12,
        textPainter.height + 6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(labelRect, const Radius.circular(5)),
        fill,
      );
      textPainter.paint(
        canvas,
        Offset(labelRect.left + 6, labelRect.top + 3),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DetectionPainter oldDelegate) =>
      oldDelegate.detections != detections;
}
