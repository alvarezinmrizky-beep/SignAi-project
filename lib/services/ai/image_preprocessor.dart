import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../core/app_config.dart';

class PreprocessedImage {
  const PreprocessedImage({
    required this.values,
    required this.imageWidth,
    required this.imageHeight,
    required this.scale,
    required this.padX,
    required this.padY,
  });

  // Urutan NCHW: seluruh bidang R, lalu G, lalu B.
  final Float32List values;
  final int imageWidth;
  final int imageHeight;
  final double scale;
  final int padX;
  final int padY;

  List<List<List<List<double>>>> toNestedInput() {
    final size = AppConfig.inputSize;
    final plane = size * size;
    return [
      List.generate(
        3,
        (channel) => List.generate(
          size,
          (y) => List<double>.generate(
            size,
            (x) => values[channel * plane + y * size + x],
            growable: false,
          ),
          growable: false,
        ),
        growable: false,
      ),
    ];
  }
}

class ImagePreprocessor {
  static PreprocessedImage prepare(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException(
        'File gambar tidak dapat dibaca. Gunakan JPG, PNG, atau WebP.',
      );
    }

    // Mengikuti orientasi EXIF kamera sebelum menghitung ukuran gambar.
    final source = img.bakeOrientation(decoded);
    final originalWidth = source.width;
    final originalHeight = source.height;
    if (originalWidth <= 0 || originalHeight <= 0) {
      throw const FormatException('Ukuran gambar tidak valid.');
    }

    const target = AppConfig.inputSize;
    final scale = (target / originalWidth) < (target / originalHeight)
        ? target / originalWidth
        : target / originalHeight;

    final resizedWidth = (originalWidth * scale).round().clamp(1, target).toInt();
    final resizedHeight = (originalHeight * scale).round().clamp(1, target).toInt();
    final padX = (target - resizedWidth) ~/ 2;
    final padY = (target - resizedHeight) ~/ 2;

    final resized = img.copyResize(
      source,
      width: resizedWidth,
      height: resizedHeight,
      interpolation: img.Interpolation.linear,
    );

    // Letterbox YOLO: area kosong diisi abu-abu 114 sebelum normalisasi.
    final canvas = img.Image(width: target, height: target, numChannels: 3);
    img.fill(canvas, color: img.ColorRgb8(114, 114, 114));
    img.compositeImage(canvas, resized, dstX: padX, dstY: padY);

    final plane = target * target;
    final values = Float32List(3 * plane);
    for (var y = 0; y < target; y++) {
      for (var x = 0; x < target; x++) {
        final pixel = canvas.getPixel(x, y);
        final offset = y * target + x;
        values[offset] = pixel.r.toDouble() / 255.0;
        values[plane + offset] = pixel.g.toDouble() / 255.0;
        values[(2 * plane) + offset] = pixel.b.toDouble() / 255.0;
      }
    }

    return PreprocessedImage(
      values: values,
      imageWidth: originalWidth,
      imageHeight: originalHeight,
      scale: scale,
      padX: padX,
      padY: padY,
    );
  }
}
