import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../models/kullanici_profil.dart';
import '../models/raf_kaydi.dart';
import '../widgets/aylik_hedef_karti.dart';

class OkumaIstatistikleriEkrani extends StatelessWidget {
  const OkumaIstatistikleriEkrani({
    super.key,
    required this.profil,
    required this.rafKayitlari,
  });

  final KullaniciProfil profil;
  final List<RafKaydi> rafKayitlari;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final okunacakSayisi = rafKayitlari
        .where((k) => k.durum == OkumaDurumu.okunacak)
        .length;
    final okunuyorSayisi = rafKayitlari
        .where((k) => k.durum == OkumaDurumu.okunuyor)
        .length;
    final okunduSayisi = rafKayitlari
        .where((k) => k.durum == OkumaDurumu.okundu)
        .length;

    final toplamOkunanSayfa = rafKayitlari.fold<int>(
      0,
      (t, k) => t + k.okunanSayfa,
    );
    final toplamHedefSayfa = rafKayitlari.fold<int>(
      0,
      (t, k) => t + k.kitap.sayfaSayisi,
    );

    final turDagilimi = <String, int>{};
    for (final kayit in rafKayitlari) {
      turDagilimi[kayit.kitap.tur] = (turDagilimi[kayit.kitap.tur] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Okuma İstatistikleri')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AylikHedefKarti(
                  okunanKitapSayisi: okunduSayisi,
                  hedefKitapSayisi: profil.hedefKitapSayisi,
                  hedefEtiketi: profil.aylikHedef,
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Raf Durum Dağılımı',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _DurumCubugu(
                          etiket: 'Okundu',
                          sayi: okunduSayisi,
                          toplam: rafKayitlari.length,
                          renk: tema.colorScheme.tertiary,
                        ),
                        const SizedBox(height: 10),
                        _DurumCubugu(
                          etiket: 'Okunuyor',
                          sayi: okunuyorSayisi,
                          toplam: rafKayitlari.length,
                          renk: tema.colorScheme.primary,
                        ),
                        const SizedBox(height: 10),
                        _DurumCubugu(
                          etiket: 'Okunacak',
                          sayi: okunacakSayisi,
                          toplam: rafKayitlari.length,
                          renk: tema.colorScheme.secondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sayfa İlerlemesi Özeti',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text('Okunan Toplam Sayfa'),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$toplamOkunanSayfa sf',
                              style: tema.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: tema.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text('Raftaki Kitapların Toplam Sayfası'),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$toplamHedefSayfa sf',
                              style: tema.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Türlere Göre Kitaplarınız',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (turDagilimi.isEmpty)
                          Text(
                            'Henüz rafınıza eklenmiş kitap yok.',
                            style: tema.textTheme.bodySmall,
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: turDagilimi.entries.map((girdi) {
                              return Chip(
                                label: Text('${girdi.key}: ${girdi.value}'),
                                backgroundColor: tema.colorScheme.primary
                                    .withValues(alpha: 0.1),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DurumCubugu extends StatelessWidget {
  const _DurumCubugu({
    required this.etiket,
    required this.sayi,
    required this.toplam,
    required this.renk,
  });

  final String etiket;
  final int sayi;
  final int toplam;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final oran = toplam <= 0 ? 0.0 : (sayi / toplam).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                etiket,
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text('$sayi kitap'),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: oran,
            minHeight: 8,
            backgroundColor: renk.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(renk),
          ),
        ),
      ],
    );
  }
}
