import 'package:flutter/material.dart';

class KitapKapak extends StatelessWidget {
  const KitapKapak({
    super.key,
    required this.baslik,
    this.kapakUrl,
    this.genislik = 72,
    this.yukseklik = 104,
    this.koseYaricapi = 12,
  });

  final String baslik;
  final String? kapakUrl;
  final double genislik;
  final double yukseklik;
  final double koseYaricapi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final yerTutucu = _YerTutucuKapak(
      baslik: baslik,
      genislik: genislik,
      yukseklik: yukseklik,
      renkSemasi: tema.colorScheme,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(koseYaricapi),
      child: SizedBox(
        width: genislik,
        height: yukseklik,
        child: kapakUrl == null || kapakUrl!.isEmpty
            ? yerTutucu
            : Image.network(
                kapakUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, yukleme) {
                  if (yukleme == null) return child;
                  return Container(
                    color: tema.colorScheme.primary.withValues(alpha: 0.08),
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => yerTutucu,
              ),
      ),
    );
  }
}

class _YerTutucuKapak extends StatelessWidget {
  const _YerTutucuKapak({
    required this.baslik,
    required this.genislik,
    required this.yukseklik,
    required this.renkSemasi,
  });

  final String baslik;
  final double genislik;
  final double yukseklik;
  final ColorScheme renkSemasi;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: genislik,
      height: yukseklik,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            renkSemasi.primary.withValues(alpha: 0.85),
            renkSemasi.secondary.withValues(alpha: 0.9),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: genislik * 0.28,
            color: Colors.white.withValues(alpha: 0.9),
          ),
          Text(
            baslik,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: genislik < 80 ? 10 : 12,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
