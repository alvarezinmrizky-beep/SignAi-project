import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/firebase/history_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _date(dynamic value) {
    if (value is Timestamp) {
      return DateFormat('dd MMM yyyy, HH:mm').format(value.toDate().toLocal());
    }
    return 'Waktu belum tersedia';
  }

  Future<void> _delete(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus riwayat?'),
        content: const Text('Data riwayat ini akan dihapus dari akun Anda.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (approved == true) {
      try {
        await action();
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus riwayat: $error')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().user!.uid;
    final service = context.read<HistoryService>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Riwayat aktivitas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 18),
            Text(
              'Hasil identifikasi',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: service.watchScans(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _HistoryMessage(
                    text: 'Riwayat identifikasi tidak dapat dimuat.',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const _HistoryMessage(
                    text: 'Belum ada riwayat identifikasi.',
                  );
                }
                return Column(
                  children: docs.map((doc) {
                    final data = doc.data();
                    final results = data['results'] as List<dynamic>? ?? [];
                    final detected = data['detected'] == true;
                    final count = results.length;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            detected
                                ? Icons.traffic_outlined
                                : Icons.search_off_outlined,
                          ),
                        ),
                        title: Text(
                          data['topLabel'] as String? ?? 'Tidak dikenali',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '$count rambu terdeteksi • ${_date(data['createdAt'])}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Hapus riwayat',
                          onPressed: () => _delete(
                            context,
                            () => service.deleteScan(uid, doc.id),
                          ),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 22),
            Text(
              'Skor kuis',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: service.watchQuizScores(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _HistoryMessage(
                    text: 'Riwayat skor kuis tidak dapat dimuat.',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const _HistoryMessage(
                    text: 'Belum ada hasil kuis yang tersimpan.',
                  );
                }
                return Column(
                  children: docs.map((doc) {
                    final data = doc.data();
                    final score = (data['score'] as num?)?.toInt() ?? 0;
                    final correct =
                        (data['correctCount'] as num?)?.toInt() ?? 0;
                    final total = (data['total'] as num?)?.toInt() ?? 0;
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.emoji_events_outlined),
                        ),
                        title: Text('Skor $score / 100'),
                        subtitle: Text(
                          '$correct dari $total jawaban benar • '
                          '${_date(data['createdAt'])}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Hapus skor',
                          onPressed: () => _delete(
                            context,
                            () => service.deleteQuizScore(uid, doc.id),
                          ),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(text),
      ),
    );
  }
}
