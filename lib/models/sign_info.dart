class SignInfo {
  const SignInfo({
    required this.classId,
    required this.name,
    required this.category,
    required this.meaning,
    required this.recommendedAction,
    required this.quizPrompt,
    required this.imageAsset,
  });

  final int classId;
  final String name;
  final String category;
  final String meaning;
  final String recommendedAction;
  final String quizPrompt;

  // Lokasi gambar rambu dalam folder assets.
  final String imageAsset;

  // Membentuk lokasi gambar berdasarkan ID kelas model.
  static String imagePathFor(int classId) {
    final id = classId.toString().padLeft(2, '0');
    return 'assets/signs/class_$id.png';
  }

  factory SignInfo.fromMap(Map<String, dynamic> map) {
    final classId = (map['classId'] as num).toInt();

    return SignInfo(
      classId: classId,
      name: map['name'] as String,
      category: map['category'] as String? ?? 'Petunjuk',
      meaning: map['meaning'] as String? ?? '',
      recommendedAction:
          map['recommendedAction'] as String? ?? '',
      quizPrompt:
          map['quizPrompt'] as String? ?? 'Apa nama rambu ini?',

      // Jika Firestore belum mempunyai imageAsset,
      // lokasi gambar dibentuk otomatis dari classId.
      imageAsset: map['imageAsset'] as String? ??
          imagePathFor(classId),
    );
  }
}