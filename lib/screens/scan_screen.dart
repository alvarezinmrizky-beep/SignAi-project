import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/sign_info.dart';
import '../providers/auth_provider.dart';
import '../providers/scan_provider.dart';
import '../services/sign_catalog_repository.dart';
import '../widgets/detection_card.dart';
import '../widgets/detection_preview.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;
  String? _fileName;
  late Future<List<SignInfo>> _catalogFuture;

  @override
  void initState() {
    super.initState();
    _catalogFuture = context.read<SignCatalogRepository>().getSigns();
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 92,
        maxWidth: 2400,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _showMessage('File gambar kosong. Pilih gambar lain.');
        return;
      }
      if (bytes.length > 12 * 1024 * 1024) {
        _showMessage('Ukuran gambar maksimal 12 MB.');
        return;
      }
      if (!mounted) return;

      context.read<ScanProvider>().reset();
      setState(() {
        _imageBytes = bytes;
        _fileName = file.name;
      });
    } catch (error) {
      _showMessage('Gambar tidak dapat dipilih: $error');
    }
  }

  Future<void> _identify() async {
    final bytes = _imageBytes;
    final user = context.read<AuthProvider>().user;
    if (bytes == null || user == null) return;

    await context.read<ScanProvider>().scan(bytes: bytes, uid: user.uid);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  SignInfo? _findSign(List<SignInfo> signs, int classId) {
    for (final sign in signs) {
      if (sign.classId == classId) return sign;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Identifikasi rambu',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ambil foto menggunakan kamera atau pilih gambar dari perangkat.',
            ),
            const SizedBox(height: 18),
            Consumer<ScanProvider>(
              builder: (context, scan, _) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: scan.isProcessing
                        ? null
                        : () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Ambil foto'),
                  ),
                  OutlinedButton.icon(
                    onPressed: scan.isProcessing
                        ? null
                        : () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Pilih gambar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (_imageBytes != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_fileName != null)
                        Text(
                          _fileName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      const SizedBox(height: 10),
                      Consumer<ScanProvider>(
                        builder: (context, scan, _) {
                          if (scan.imageWidth > 0 &&
                              scan.imageHeight > 0 &&
                              scan.detections.isNotEmpty) {
                            return DetectionPreview(
                              bytes: _imageBytes!,
                              width: scan.imageWidth,
                              height: scan.imageHeight,
                              detections: scan.detections,
                            );
                          }
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(
                              _imageBytes!,
                              height: 280,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const SizedBox(
                                height: 160,
                                child: Center(
                                  child: Text('Gambar tidak dapat dibuka.'),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: Consumer<ScanProvider>(
                          builder: (context, scan, _) => FilledButton.icon(
                            onPressed: scan.isProcessing ? null : _identify,
                            icon: scan.isProcessing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome),
                            label: Text(
                              scan.isProcessing
                                  ? 'Sedang mengidentifikasi...'
                                  : 'Identifikasi dengan AI',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Consumer<ScanProvider>(
              builder: (context, scan, _) {
                if (scan.error != null) {
                  return _MessageCard(
                    icon: Icons.error_outline,
                    message: scan.error!,
                    isError: true,
                  );
                }
                if (scan.isProcessing) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(22),
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Model sedang memproses gambar...'),
                        ],
                      ),
                    ),
                  );
                }
                if (scan.imageWidth == 0 || _imageBytes == null) {
                  return const SizedBox.shrink();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (scan.saveWarning != null) ...[
                      _MessageCard(
                        icon: Icons.cloud_off_outlined,
                        message: scan.saveWarning!,
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (scan.detections.isEmpty)
                      const _MessageCard(
                        icon: Icons.search_off_rounded,
                        message:
                            'Tidak ada rambu yang terdeteksi dengan confidence '
                            'minimal 25%. Coba foto yang lebih jelas, dekatkan '
                            'objek, dan pastikan rambu terlihat utuh.',
                      )
                    else
                      FutureBuilder<List<SignInfo>>(
                        future: _catalogFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          if (snapshot.hasError) {
                            return const _MessageCard(
                              icon: Icons.info_outline,
                              message:
                                  'Deteksi berhasil, tetapi katalog arti rambu '
                                  'belum dapat dimuat.',
                            );
                          }

                          final signs = snapshot.data ?? const <SignInfo>[];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hasil identifikasi (${scan.detections.length})',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Confidence menunjukkan tingkat keyakinan '
                                'model, bukan jaminan bahwa prediksi selalu benar.',
                              ),
                              const SizedBox(height: 10),
                              ...scan.detections.map(
                                (detection) => DetectionCard(
                                  detection: detection,
                                  sign: _findSign(signs, detection.classId),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.message,
    this.isError = false,
  });

  final IconData icon;
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isError ? Colors.red : const Color(0xFF176B5B),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}
