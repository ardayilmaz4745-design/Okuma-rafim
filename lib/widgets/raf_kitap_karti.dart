import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../models/raf_kaydi.dart';
import 'kitap_kapak.dart';

class RafKitapKarti extends StatelessWidget {
  const RafKitapKarti({
    super.key,
    required this.kayit,
    required this.onDurumDegisti,
    required this.onSayfaDegisti,
    required this.onKaldir,
    required this.onDetayAc,
  });

  final RafKaydi kayit;
  final ValueChanged<OkumaDurumu> onDurumDegisti;
  final ValueChanged<int> onSayfaDegisti;
  final VoidCallback onKaldir;
  final VoidCallback onDetayAc;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kitap = kayit.kitap;
    final durumRengi = _durumRengi(tema.colorScheme, kayit.durum);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onDetayAc,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KitapKapak(
                    baslik: kitap.baslik,
                    kapakUrl: kitap.kapakUrl,
                    genislik: 64,
                    yukseklik: 94,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kitap.baslik,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          kitap.yazar,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: durumRengi.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            kayit.durum.etiket,
                            style: tema.textTheme.labelMedium?.copyWith(
                              color: durumRengi,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Raftan çıkar',
                    onPressed: onKaldir,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: tema.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Okuma Durumu',
              style: tema.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: OkumaDurumu.values.map((durum) {
                final secili = kayit.durum == durum;
                return ChoiceChip(
                  label: Text(durum.etiket),
                  selected: secili,
                  onSelected: (_) => onDurumDegisti(durum),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Sayfa İlerlemesi',
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${kayit.okunanSayfa} / ${kitap.sayfaSayisi} sf (%${kayit.ilerlemeYuzdesi})',
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tema.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: kayit.ilerlemeOrani,
                minHeight: 8,
                backgroundColor: tema.colorScheme.primary.withValues(
                  alpha: 0.12,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(durumRengi),
              ),
            ),
            SliderTheme(
              data: SliderTheme.of(
                context,
              ).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
              child: Slider(
                value: kayit.okunanSayfa.toDouble().clamp(
                  0,
                  kitap.sayfaSayisi.toDouble(),
                ),
                min: 0,
                max: kitap.sayfaSayisi > 0 ? kitap.sayfaSayisi.toDouble() : 1,
                divisions: kitap.sayfaSayisi > 1 ? kitap.sayfaSayisi : 1,
                label: '${kayit.okunanSayfa} sf',
                onChanged: (deger) => onSayfaDegisti(deger.round()),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _SayfaAdimButonu(
                    etiket: '-10 sf',
                    onPressed: kayit.okunanSayfa > 0
                        ? () => onSayfaDegisti(
                            (kayit.okunanSayfa - 10).clamp(
                              0,
                              kitap.sayfaSayisi,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SayfaAdimButonu(
                    etiket: '+10 sf',
                    onPressed: kayit.okunanSayfa < kitap.sayfaSayisi
                        ? () => onSayfaDegisti(
                            (kayit.okunanSayfa + 10).clamp(
                              0,
                              kitap.sayfaSayisi,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SayfaAdimButonu(
                    etiket: 'Tamamla',
                    onPressed: kayit.okunanSayfa < kitap.sayfaSayisi
                        ? () => onSayfaDegisti(kitap.sayfaSayisi)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _durumRengi(ColorScheme semasi, OkumaDurumu durum) {
    switch (durum) {
      case OkumaDurumu.okunacak:
        return semasi.secondary;
      case OkumaDurumu.okunuyor:
        return semasi.primary;
      case OkumaDurumu.okundu:
        return semasi.tertiary;
    }
  }
}

class _SayfaAdimButonu extends StatelessWidget {
  const _SayfaAdimButonu({required this.etiket, required this.onPressed});

  final String etiket;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: const Size(0, 34),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          etiket,
          maxLines: 1,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
