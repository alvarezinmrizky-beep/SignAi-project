// finle ini dibuat untuk 
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';

import '../../core/app_config.dart';
import 'ai_engine_interface.dart';
import 'image_preprocessor.dart';
import 'yolo_decoder.dart';

AiEngine createAiEngine() => WebAiEngine();

class WebAiEngine implements AiEngine {
  LiteRtInterpreter? _interpreter;
  final YoloDecoder _decoder = YoloDecoder();

  Future<void> _load() async {
    if (_interpreter != null) return;

    // Model dibaca sebagai bytes agar jalur browser tetap kompatibel.
    final data = await rootBundle.load(AppConfig.modelAsset);
    final modelBytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    // Chrome/Edge memakai WebGPU bila tersedia; browser lain memakai WASM.
    final accelerator = await resolveWebAccelerator('auto');
    _interpreter = await LiteRtInterpreter.fromBytes(
      modelBytes,
      accelerator: accelerator,
    );
  }

  @override
  Future<AiScanResult> detect(Uint8List imageBytes) async {
    await _load();
    final prepared = ImagePreprocessor.prepare(imageBytes);
    final output = Float32List(
      AppConfig.outputChannels * AppConfig.anchorCount,
    );

    await _interpreter!.runForMultipleInputs(
      <Object>[prepared.values],
      <int, Object>{0: output},
    );

    return AiScanResult(
      detections: _decoder.decode(output, prepared),
      imageWidth: prepared.imageWidth,
      imageHeight: prepared.imageHeight,
    );
  }

  @override
  Future<void> dispose() async {
    _interpreter?.close();
    _interpreter = null;
  }
}
