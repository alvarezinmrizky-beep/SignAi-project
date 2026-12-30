import 'package:flutter/foundation.dart';

import '../core/app_config.dart';
import '../models/detection.dart';
import '../services/ai/ai_engine_factory.dart';
import '../services/ai/ai_engine_interface.dart';
import '../services/firebase/history_service.dart';

class ScanProvider extends ChangeNotifier {
  ScanProvider(this._historyService);

  final HistoryService _historyService;
  AiEngine? _engine;

  bool isProcessing = false;
  String? error;
  String? saveWarning;
  List<Detection> detections = const [];
  int imageWidth = 0;
  int imageHeight = 0;

  Future<void> scan({
    required Uint8List bytes,
    required String uid,
  }) async {
    if (bytes.isEmpty) {
      error = 'File gambar kosong.';
      notifyListeners();
      return;
    }
    if (bytes.length > AppConfig.maxImageBytes) {
      error = 'Ukuran gambar melebihi 12 MB. Pilih gambar yang lebih kecil.';
      notifyListeners();
      return;
    }

    isProcessing = true;
    error = null;
    saveWarning = null;
    detections = const [];
    notifyListeners();

    try {
      _engine ??= createAiEngine();
      final result = await _engine!.detect(bytes);
      detections = result.detections;
      imageWidth = result.imageWidth;
      imageHeight = result.imageHeight;

      // Hasil AI tetap ditampilkan meskipun penyimpanan riwayat gagal.
      try {
        await _historyService
            .saveScan(
              uid: uid,
              detections: result.detections,
              imageWidth: result.imageWidth,
              imageHeight: result.imageHeight,
            )
            .timeout(const Duration(seconds: 6));
      } catch (_) {
        saveWarning =
            'Hasil berhasil dianalisis, tetapi riwayat belum tersimpan. '
            'Periksa koneksi Firebase.';
      }
    } catch (exception) {
      error = 'Gagal melakukan identifikasi: $exception';
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  void reset() {
    error = null;
    saveWarning = null;
    detections = const [];
    imageWidth = 0;
    imageHeight = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _engine?.dispose();
    super.dispose();
  }
}
