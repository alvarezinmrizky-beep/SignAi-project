import 'dart:typed_data';

import '../../models/detection.dart';

class AiScanResult {
  const AiScanResult({
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
  });

  final List<Detection> detections;
  final int imageWidth;
  final int imageHeight;
}

abstract class AiEngine {
  Future<AiScanResult> detect(Uint8List imageBytes);
  Future<void> dispose();
}
