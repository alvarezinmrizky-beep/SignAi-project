import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/app_config.dart';
import '../models/quiz_question.dart';
import '../models/sign_info.dart';
import '../services/firebase/history_service.dart';
import '../services/sign_catalog_repository.dart';

class QuizProvider extends ChangeNotifier {
  QuizProvider(this._catalog, this._history);

  final SignCatalogRepository _catalog;
  final HistoryService _history;

  bool isLoading = false;
  bool isAnswered = false;
  bool isFinished = false;
  bool isSaving = false;
  String? error;
  String? saveWarning;

  List<QuizQuestion> questions = const [];
  List<SignInfo> signs = const [];
  int currentIndex = 0;
  int correctCount = 0;
  int? selectedClassId;

  QuizQuestion? get currentQuestion =>
      questions.isEmpty || currentIndex >= questions.length
          ? null
          : questions[currentIndex];

  double get progress =>
      questions.isEmpty ? 0 : (currentIndex + 1) / questions.length;

  SignInfo? signById(int id) {
    for (final sign in signs) {
      if (sign.classId == id) return sign;
    }
    return null;
  }

  Future<void> startQuiz() async {
    isLoading = true;
    isSaving = false;
    isFinished = false;
    isAnswered = false;
    saveWarning = null;
    error = null;
    currentIndex = 0;
    correctCount = 0;
    selectedClassId = null;
    questions = const [];
    signs = const [];
    notifyListeners();

    try {
      signs = await _catalog.getSigns();
      final bank = await _catalog.getQuizQuestions(signs);
      if (bank.length < 4 || signs.length < 4) {
        throw StateError('Bank soal belum memiliki minimal 4 pilihan rambu.');
      }

      final random = Random();
      bank.shuffle(random);
      final selected = bank.take(
        min(AppConfig.quizQuestionCount, bank.length),
      );

      questions = selected.map((question) {
        final distractors = signs
            .where((sign) => sign.classId != question.answerClassId)
            .map((sign) => sign.classId)
            .toList()
          ..shuffle(random);
        final options = <int>[
          question.answerClassId,
          ...distractors.take(3),
        ]..shuffle(random);

        return question.copyWith(options: options);
      }).toList();
    } catch (exception) {
      error = 'Bank kuis tidak dapat dimuat: $exception';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void answer(int classId) {
    final question = currentQuestion;
    if (question == null || isAnswered || isFinished) return;
    selectedClassId = classId;
    isAnswered = true;
    if (classId == question.answerClassId) correctCount++;
    notifyListeners();
  }

  Future<void> next(String uid) async {
    if (!isAnswered || isFinished) return;

    if (currentIndex + 1 < questions.length) {
      currentIndex++;
      selectedClassId = null;
      isAnswered = false;
      notifyListeners();
      return;
    }

    isFinished = true;
    isSaving = true;
    notifyListeners();
    try {
      await _history
          .saveQuizScore(
            uid: uid,
            correctCount: correctCount,
            total: questions.length,
          )
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      saveWarning = 'Skor tampil, tetapi riwayat skor gagal disimpan.';
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
