import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/sign_info.dart';
import '../services/sign_catalog_repository.dart';
import '../widgets/sign_image.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  String _category = 'Semua';
  late Future<List<SignInfo>> _future;

  static const _categories = [
    'Semua',
    'Peringatan',
    'Larangan',
    'Perintah',
    'Petunjuk',
  ];

  @override
  void initState() {
    super.initState();
    _future = context.read<SignCatalogRepository>().getSigns();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: FutureBuilder<List<SignInfo>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('Katalog rambu tidak dapat dimuat.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final signs = snapshot.data!;
            final query = _search.text.toLowerCase();
            final filtered = signs.where((sign) {
              final matchesText = sign.name.toLowerCase().contains(query) ||
                  sign.meaning.toLowerCase().contains(query);
              final matchesCategory =
                  _category == 'Semua' || sign.category == _category;
              return matchesText && matchesCategory;
            }).toList();

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Katalog rambu',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text('${signs.length} class rambu dari model'),
                const SizedBox(height: 14),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari nama atau arti rambu...',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((category) {
                    return ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('Rambu tidak ditemukan.')),
                  )
                else
                  ...filtered.map(
                    (sign) => Card(
                      child: ExpansionTile(
                        leading: SignImage(
                          assetPath: sign.imageAsset,
                          width: 75,
                          height: 75,
                        ),
                        title: Text(
                          sign.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(sign.category),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        children: [
                           Center(
                            child: SignImage(
                              assetPath: sign.imageAsset,
                              width: 200,
                              height: 180,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Arti rambu',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(sign.meaning),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Anjuran tindakan',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(sign.recommendedAction),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Keterangan edukasi disusun berdasarkan label kelas model. '
                  'Cocokkan rambu dan ketentuan resmi di lapangan.',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
