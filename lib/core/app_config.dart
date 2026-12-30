class AppConfig {
  static const String appName = 'SignAI';
  static const String modelAsset = 'assets/models/best.tflite';

  // Nilai diperiksa langsung dari tensor best.tflite.
  static const int inputSize = 640;
  static const int inputChannels = 3;
  static const int classCount = 30;
  static const int outputChannels = 34; // 4 koordinat + 30 skor kelas
  static const int anchorCount = 8400;

  static const double confidenceThreshold = 0.25;
  static const double iouThreshold = 0.45;
  static const int maxDetections = 20;
  static const int maxImageBytes = 12 * 1024 * 1024;
  static const int quizQuestionCount = 10;
}
