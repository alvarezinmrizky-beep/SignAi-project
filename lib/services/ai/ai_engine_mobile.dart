import 'dart:typed_data';

import 'package:flutter_litert/flutter_litert.dart';

import '../../core/app_config.dart';
import 'ai_engine_interface.dart';
import 'image_preprocessor.dart';
import 'yolo_decoder.dart';

AiEngine createAiEngine() => MobileAiEngine();

class MobileAiEngine implements AiEngine {
  Interpreter? _interpreter;
  final YoloDecoder _decoder = YoloDecoder();

  Future<void> _load() async {
    if (_interpreter != null) return;

    final options = InterpreterOptions()..threads = 4;
    final interpreter = await Interpreter.fromAsset(
      AppConfig.modelAsset,
      options: options,
    );

    final inputShape = interpreter.getInputTensor(0).shape;
    final outputShape = interpreter.getOutputTensor(0).shape;
    const expectedInput = [1, 3, 640, 640];
    const expectedOutput = [1, 34, 8400];

    if (!_sameShape(inputShape, expectedInput) ||
        !_sameShape(outputShape, expectedOutput)) {
      interpreter.close();
      throw StateError(
        'Bentuk tensor model tidak sesuai. '
        'Input: $inputShape, output: $outputShape.',
      );
    }
    _interpreter = interpreter;
  }

  bool _sameShape(List<int> actual, List<int> expected) {
    if (actual.length != expected.length) return false;
    for (var i = 0; i < actual.length; i++) {
      if (actual[i] != expected[i]) return false;
    }
    return true;
  }

  @override
  Future<AiScanResult> detect(Uint8List imageBytes) async {
    await _load();
    final prepared = ImagePreprocessor.prepare(imageBytes);

    final output = List.generate(
      1,
      (_) => List.generate(
        AppConfig.outputChannels,
        (_) => List<double>.filled(AppConfig.anchorCount, 0),
      ),
    );

    _interpreter!.run(prepared.toNestedInput(), output);
    final flat = YoloDecoder.flattenNestedOutput(output);
    final detections = _decoder.decode(flat, prepared);

    return AiScanResult(
      detections: detections,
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
