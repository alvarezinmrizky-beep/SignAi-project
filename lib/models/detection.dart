class Detection {
  const Detection({
    required this.classId,
    required this.label,
    required this.confidence,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final int classId;
  final String label;
  final double confidence;

  // Koordinat bounding box dinormalisasi terhadap gambar asli (0 sampai 1).
  final double left;
  final double top;
  final double right;
  final double bottom;

  Map<String, dynamic> toMap() => {
        'classId': classId,
        'label': label,
        'confidence': confidence,
        'box': {
          'left': left,
          'top': top,
          'right': right,
          'bottom': bottom,
        },
      };

  factory Detection.fromMap(Map<String, dynamic> map) {
    final box = Map<String, dynamic>.from(map['box'] as Map? ?? {});
    return Detection(
      classId: (map['classId'] as num?)?.toInt() ?? -1,
      label: map['label'] as String? ?? 'Tidak diketahui',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0,
      left: (box['left'] as num?)?.toDouble() ?? 0,
      top: (box['top'] as num?)?.toDouble() ?? 0,
      right: (box['right'] as num?)?.toDouble() ?? 0,
      bottom: (box['bottom'] as num?)?.toDouble() ?? 0,
    );
  }
}
