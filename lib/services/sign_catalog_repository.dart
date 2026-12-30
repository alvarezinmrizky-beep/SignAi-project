import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/quiz_question.dart';
import '../models/sign_info.dart';

class SignCatalogRepository {
  SignCatalogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  List<SignInfo>? _cache;

  Future<List<SignInfo>> getSigns({bool refresh = false}) async {
    if (_cache != null && !refresh) return _cache!;

    // Firestore menjadi sumber utama jika dokumen sudah di-seed.
    try {
      final snapshot = await _firestore.collection('sign_catalog').get().timeout(const Duration(seconds: 4));
      if (snapshot.docs.isNotEmpty) {
        final signs = snapshot.docs
            .map((doc) => SignInfo.fromMap(doc.data()))
            .toList()
          ..sort((a, b) => a.classId.compareTo(b.classId));
        _cache = signs;
        return signs;
      }
    } catch (_) {
      // Saat offline, katalog lokal tetap dapat digunakan.
    }

    final raw = await rootBundle.loadString('assets/data/sign_catalog.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _cache = list
        .map((item) => SignInfo.fromMap(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList()
      ..sort((a, b) => a.classId.compareTo(b.classId));
    return _cache!;
  }

  Future<List<QuizQuestion>> getQuizQuestions(
    List<SignInfo> signs,
  ) async {
    try {
      final snapshot = await _firestore.collection('quiz_questions').get().timeout(const Duration(seconds: 4));
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => QuizQuestion.fromMap(doc.id, doc.data()))
            .toList();
      }
    } catch (_) {
      // Gunakan bank lokal bila koneksi tidak tersedia.
    }

    return signs
    .map(
      (sign) => QuizQuestion(
        id: sign.classId.toString(),
        prompt: sign.quizPrompt,
        answerClassId: sign.classId,
        explanation: sign.meaning,
        imageAsset: sign.imageAsset,
      ),
    )
    .toList();
  }
}
