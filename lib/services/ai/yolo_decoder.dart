import 'dart:typed_data';

import '../../core/app_config.dart';
import '../../models/detection.dart';
import 'image_preprocessor.dart';

class YoloDecoder {
  // Tensor model: [1, 34, 8400], dengan susunan channel-major.
  List<Detection> decode(
    Float32List output,
    PreprocessedImage image, {
    double confidenceThreshold = AppConfig.confidenceThreshold,
    double iouThreshold = AppConfig.iouThreshold,
  }) {
    final expected = AppConfig.outputChannels * AppConfig.anchorCount;
    if (output.length != expected) {
      throw StateError(
        'Ukuran output model tidak sesuai. '
        'Diharapkan $expected nilai, diterima ${output.length}.',
      );
    }

    const anchors = AppConfig.anchorCount;
    const target = AppConfig.inputSize;
    final candidates = <Detection>[];

    for (var i = 0; i < anchors; i++) {
      var bestClass = -1;
      var bestScore = 0.0;

      for (var c = 0; c < AppConfig.classCount; c++) {
        final score = output[(4 + c) * anchors + i].toDouble();
        if (score > bestScore) {
          bestScore = score;
          bestClass = c;
        }
      }
      if (bestClass < 0 || bestScore < confidenceThreshold) continue;

      // _NormalizeCoords pada model menormalkan xywh terhadap ukuran input.
      final cx = output[i] * target;
      final cy = output[anchors + i] * target;
      final width = output[(2 * anchors) + i] * target;
      final height = output[(3 * anchors) + i] * target;

      if (!cx.isFinite ||
          !cy.isFinite ||
          !width.isFinite ||
          !height.isFinite ||
          width <= 0 ||
          height <= 0) {
        continue;
      }

      // Hilangkan padding letterbox, lalu ubah ke koordinat gambar asli.
      final leftPx = (cx - width / 2 - image.padX) / image.scale;
      final topPx = (cy - height / 2 - image.padY) / image.scale;
      final rightPx = (cx + width / 2 - image.padX) / image.scale;
      final bottomPx = (cy + height / 2 - image.padY) / image.scale;

      final left = (leftPx / image.imageWidth).clamp(0.0, 1.0).toDouble();
      final top = (topPx / image.imageHeight).clamp(0.0, 1.0).toDouble();
      final right = (rightPx / image.imageWidth).clamp(0.0, 1.0).toDouble();
      final bottom = (bottomPx / image.imageHeight).clamp(0.0, 1.0).toDouble();
      if (right <= left || bottom <= top) continue;

      candidates.add(
        Detection(
          classId: bestClass,
          label: _classNames[bestClass],
          confidence: bestScore,
          left: left,
          top: top,
          right: right,
          bottom: bottom,
        ),
      );
    }

    candidates.sort((a, b) => b.confidence.compareTo(a.confidence));
    final kept = <Detection>[];

    // NMS per kelas: kotak kelas berbeda tidak saling menghapus.
    for (final candidate in candidates) {
      final suppressed = kept.any(
        (existing) =>
            existing.classId == candidate.classId &&
            _iou(existing, candidate) > iouThreshold,
      );
      if (!suppressed) {
        kept.add(candidate);
        if (kept.length >= AppConfig.maxDetections) break;
      }
    }
    return kept;
  }

  static Float32List flattenNestedOutput(Object output) {
    final batch = output as List;
    final channels = batch.first as List;
    final flat = Float32List(AppConfig.outputChannels * AppConfig.anchorCount);
    for (var c = 0; c < AppConfig.outputChannels; c++) {
      final channel = channels[c] as List;
      for (var i = 0; i < AppConfig.anchorCount; i++) {
        flat[c * AppConfig.anchorCount + i] = (channel[i] as num).toDouble();
      }
    }
    return flat;
  }

  double _iou(Detection a, Detection b) {
    final x1 = a.left > b.left ? a.left : b.left;
    final y1 = a.top > b.top ? a.top : b.top;
    final x2 = a.right < b.right ? a.right : b.right;
    final y2 = a.bottom < b.bottom ? a.bottom : b.bottom;
    final intersection = (x2 - x1).clamp(0.0, 1.0).toDouble() *
        (y2 - y1).clamp(0.0, 1.0).toDouble();
    final areaA = (a.right - a.left) * (a.bottom - a.top);
    final areaB = (b.right - b.left) * (b.bottom - b.top);
    final union = areaA + areaB - intersection;
    return union <= 0 ? 0 : intersection / union;
  }

  static const List<String> _classNames = [
    'Balai Pertolongan Pertama',
    'Banyak Anak-Anak',
    'Dilarang Belok Kanan',
    'Dilarang Berhenti',
    'Dilarang Berjalan Terus',
    'Dilarang Masuk',
    'Dilarang Mendahului',
    'Dilarang Parkir',
    'Dilarang Putar Balik',
    'Gereja',
    'Hati-Hati',
    'Jalur Penyebrangan',
    'Lampu Lalu Lintas',
    'Larangan Kecepatan - 30km-jam',
    'Larangan Kecepatan - 40km-jam',
    'Larangan Kendaraan MST - 10 Ton',
    'Masjid',
    'Pemberhentian Bus',
    'Perintah Ikuti Bundaran',
    'Perintah Jalur Sepeda',
    'Perintah Lajur Kiri',
    'Perintah Pilih Satu Jalur',
    'Persimpangan 3 Prioritas',
    'Persimpangan 3 Sisi Kanan Prioritas',
    'Persimpangan 3 Sisi Kiri Prioritas',
    'Persimpangan Empat',
    'Putar Balik',
    'Rumah Sakit',
    'SPBU',
    'Tempat Parkir',
  ];
}
