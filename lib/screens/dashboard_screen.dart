import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 850;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF176B5B), Color(0xFF2A927C)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.traffic_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Kenali rambu, pahami artinya.',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gunakan AI untuk mengenali rambu lalu lintas dan '
                    'pelajari tindakan yang tepat saat berkendara.',
                    style: TextStyle(color: Colors.white, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.tonalIcon(
                    onPressed: () => onNavigate(1),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Mulai identifikasi'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Fitur SignAI',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 14),
            if (horizontal)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _FeatureCard(
                      icon: Icons.document_scanner_outlined,
                      title: 'Identifikasi AI',
                      description:
                          'Deteksi satu atau beberapa rambu dari foto.',
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _FeatureCard(
                      icon: Icons.quiz_outlined,
                      title: 'Kuis rambu',
                      description: 'Latih pemahaman melalui 10 soal acak.',
                      onTap: () => onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _FeatureCard(
                      icon: Icons.menu_book_outlined,
                      title: 'Katalog rambu',
                      description: 'Pelajari kategori, arti, dan tindakan.',
                      onTap: () => onNavigate(4),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _FeatureCard(
                    icon: Icons.document_scanner_outlined,
                    title: 'Identifikasi AI',
                    description:
                        'Deteksi satu atau beberapa rambu dari foto.',
                    onTap: () => onNavigate(1),
                  ),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.quiz_outlined,
                    title: 'Kuis rambu',
                    description: 'Latih pemahaman melalui 10 soal acak.',
                    onTap: () => onNavigate(2),
                  ),
                  const SizedBox(height: 12),
                  _FeatureCard(
                    icon: Icons.menu_book_outlined,
                    title: 'Katalog rambu',
                    description: 'Pelajari kategori, arti, dan tindakan.',
                    onTap: () => onNavigate(4),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF176B5B)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'SignAI merupakan media edukasi. Hasil AI dapat keliru. '
                        'Selalu ikuti rambu resmi, marka jalan, dan arahan '
                        'petugas lalu lintas.',
                        style: TextStyle(height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(description),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
