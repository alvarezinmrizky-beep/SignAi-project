import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/sign_image.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final user = context.read<AuthProvider>().user;
        if (user != null) {
          context.read<QuizProvider>().startQuiz();
        }
      });
    }
  }

  Future<void> _restart() async {
    final user = context.read<AuthProvider>().user;
    if (user != null) await context.read<QuizProvider>().startQuiz();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final user = context.watch<AuthProvider>().user;
    // center ini untuk 
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Builder(
            builder: (context) {
              if (quiz.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (quiz.error != null) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(quiz.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _restart,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                );
              }
              if (quiz.questions.isEmpty) {
                return Center(
                  child: FilledButton(
                    onPressed: _restart,
                    child: const Text('Mulai kuis'),
                  ),
                );
              }
              if (quiz.isFinished) {
                final total = quiz.questions.length;
                final percentage =
                    total == 0 ? 0 : (quiz.correctCount * 100 / total).round();
                return Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.emoji_events_outlined,
                            size: 58,
                            color: Color(0xFF176B5B),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Kuis selesai!',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$percentage',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const Text('Skor dari 100'),
                          const SizedBox(height: 10),
                          Text(
                            '${quiz.correctCount} benar dari $total soal',
                          ),
                          if (quiz.saveWarning != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              quiz.saveWarning!,
                              style: const TextStyle(color: Colors.deepOrange),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (quiz.isSaving) ...[
                            const SizedBox(height: 12),
                            const CircularProgressIndicator(),
                          ],
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: _restart,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Ulangi kuis'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final question = quiz.currentQuestion!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Kuis pengenalan rambu',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Soal ${quiz.currentIndex + 1} dari ${quiz.questions.length}'),
                      Text('${(quiz.progress * 100).round()}%'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: quiz.progress),
                  const SizedBox(height: 18),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: SignImage(
                                  assetPath: question.imageAsset,
                                  width: 250,
                                  height: 210,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                question.prompt,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 20),
                              ...question.options.map((classId) {
                                final sign = quiz.signById(classId);
                                final isSelected =
                                    quiz.selectedClassId == classId;
                                final isCorrect =
                                    question.answerClassId == classId;
                                Color? background;
                                if (quiz.isAnswered && isCorrect) {
                                  background = Colors.green.shade100;
                                } else if (quiz.isAnswered && isSelected) {
                                  background = Colors.red.shade100;
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: background,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 15,
                                        ),
                                        alignment: Alignment.centerLeft,
                                      ),
                                      onPressed: quiz.isAnswered
                                          ? null
                                          : () => context
                                              .read<QuizProvider>()
                                              .answer(classId),
                                      child: Text(
                                        sign?.name ?? 'Pilihan $classId',
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (quiz.isAnswered) ...[
                                const Divider(height: 24),
                                Text(
                                  quiz.selectedClassId ==
                                          question.answerClassId
                                      ? 'Jawaban benar!'
                                      : 'Jawaban belum tepat.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: quiz.selectedClassId ==
                                            question.answerClassId
                                        ? Colors.green.shade800
                                        : Colors.red.shade800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(question.explanation),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: !quiz.isAnswered || user == null
                        ? null
                        : () => context
                            .read<QuizProvider>()
                            .next(user.uid),
                    child: Text(
                      quiz.currentIndex == quiz.questions.length - 1
                          ? 'Lihat hasil'
                          : 'Soal berikutnya',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
