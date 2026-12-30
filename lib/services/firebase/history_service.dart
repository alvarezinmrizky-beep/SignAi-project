import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/detection.dart';

class HistoryService {
  HistoryService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _scans(String uid) =>
      _firestore.collection('users').doc(uid).collection('scan_history');

  CollectionReference<Map<String, dynamic>> _scores(String uid) =>
      _firestore.collection('users').doc(uid).collection('quiz_scores');

  Future<void> saveScan({
    required String uid,
    required List<Detection> detections,
    required int imageWidth,
    required int imageHeight,
  }) async {
    await _scans(uid).add({
      'detected': detections.isNotEmpty,
      'topLabel': detections.isEmpty ? 'Tidak dikenali' : detections.first.label,
      'maxConfidence':
          detections.isEmpty ? 0.0 : detections.first.confidence,
      'imageWidth': imageWidth,
      'imageHeight': imageHeight,
      'results': detections.map((detection) => detection.toMap()).toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchScans(String uid) =>
      _scans(uid)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots();

  Future<void> deleteScan(String uid, String documentId) =>
      _scans(uid).doc(documentId).delete();

  Future<void> saveQuizScore({
    required String uid,
    required int correctCount,
    required int total,
  }) async {
    await _scores(uid).add({
      'correctCount': correctCount,
      'total': total,
      'score': total == 0 ? 0 : (correctCount * 100 / total).round(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchQuizScores(String uid) =>
      _scores(uid)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots();

  Future<void> deleteQuizScore(String uid, String documentId) =>
      _scores(uid).doc(documentId).delete();
}
