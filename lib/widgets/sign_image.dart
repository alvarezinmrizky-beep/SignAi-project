import 'package:material_ui/material_ui.dart';

class SignImage extends StatelessWidget {
  const SignImage({
    super.key,
    required this.assetPath,
    this.width = 100,
    this.height = 100,
  });

  final String assetPath;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,

        // Menampilkan ikon cadangan jika gambar belum tersedia.
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(
              Icons.traffic,
              size: 45,
              color: Colors.grey,
            ),
          );
        },
      ),
    );
  }
}