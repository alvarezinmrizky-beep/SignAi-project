import 'package:material_ui/material_ui.dart';

import '../models/detection.dart';
import '../models/sign_info.dart';

class DetectionCard extends StatelessWidget {
  const DetectionCard({
    super.key,
    required this.detection,
    required this.sign,
  });

  final Detection detection;
  final SignInfo? sign;

  @override
  Widget build(BuildContext context) {
    final percent = (detection.confidence * 100).toStringAsFixed(1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_outlined, color: Color(0xFF176B5B)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    detection.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Chip(label: Text('$percent%')),
              ],
            ),
            if (sign != null) ...[
              Text('Kategori: ${sign!.category}'),
              const SizedBox(height: 8),
              Text(sign!.meaning),
              const SizedBox(height: 8),
              Text(
                'Anjuran tindakan',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(sign!.recommendedAction),
            ],
          ],
        ),
      ),
    );
  }
}
