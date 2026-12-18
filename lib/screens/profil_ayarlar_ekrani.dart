import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../models/kitap.dart';
import '../models/kullanici_profil.dart';
import '../models/raf_kaydi.dart';
import '../widgets/aylik_hedef_karti.dart';
import 'okuma_istatistikleri_ekrani.dart';

class ProfilAyarlarEkrani extends StatelessWidget {
  const ProfilAyarlarEkrani({
    super.key,
    required this.profil,
    required this.rafKayitlari,
    required this.koyuTema,
    required this.onTemaDegistir,
    required this.onCikisYap,
  });

  final KullaniciProfil profil;
  final List<RafKaydi> rafKayitlari;
  final bool koyuTema;
  final ValueChanged<bool> onTemaDegistir;
  final Future<void> Function() onCikisYap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final okunanKitapSayisi = rafKayitlari
        .where((k) => k.durum == OkumaDurumu.okundu)
        .length;
    final okunanToplamSayfa = rafKayitlari.fold<int>(
      0,
      (toplam, k) => toplam + k.okunanSayfa,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Profil ve Ayarlar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: tema.colorScheme.primary,
                          child: Text(
                            profil.adSoyad.isNotEmpty
                                ? profil.adSoyad.trim()[0].toUpperCase()
                                : 'O',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profil.adSoyad,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: tema.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                profil.eposta,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tema.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: tema.colorScheme.secondary.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Hedef: ${profil.aylikHedef}',
                                  style: tema.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: tema.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _OzetKutu(
                        baslik: 'Okunan Kitap',
                        deger: '$okunanKitapSayisi',
                        ikon: Icons.check_circle_outline_rounded,
                        renk: tema.colorScheme.tertiary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OzetKutu(
                        baslik: 'Okunan Sayfa',
                        deger: '$okunanToplamSayfa',
                        ikon: Icons.menu_book_rounded,
                        renk: tema.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AylikHedefKarti(
                  okunanKitapSayisi: okunanKitapSayisi,
                  hedefKitapSayisi: profil.hedefKitapSayisi,
                  hedefEtiketi: profil.aylikHedef,
                  onDetayTiklandi: () {
                    Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OkumaIstatistikleriEkrani(
                          profil: profil,
                          rafKayitlari: rafKayitlari,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.analytics_outlined,
                          color: tema.colorScheme.primary,
                        ),
                        title: const Text('Okuma İstatistikleri'),
                        subtitle: const Text(
                          'Aylık hedef ve tür dağılımını görüntüle',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OkumaIstatistikleriEkrani(
                                profil: profil,
                                rafKayitlari: rafKayitlari,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: Icon(
                          koyuTema
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: tema.colorScheme.secondary,
                        ),
                        title: const Text('Koyu Tema'),
                        subtitle: Text(
                          koyuTema
                              ? 'Koyu görünüm etkin'
                              : 'Açık görünüm etkin',
                        ),
                        value: koyuTema,
                        onChanged: onTemaDegistir,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 20,
                              color: tema.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Geliştirici Öğrenci Bilgileri',
                                style: tema.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Ad Soyad: ${AppConstants.ogrenciAdSoyad}'),
                        const SizedBox(height: 4),
                        Text('Öğrenci No: ${AppConstants.ogrenciNumarasi}'),
                        const SizedBox(height: 4),
                        Text(
                          'Ders: ${AppConstants.dersAdi}',
                          style: tema.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () async {
                    final onay = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Çıkış Yap'),
                        content: const Text(
                          'Hesabınızdan çıkış yapmak istediğinize emin misiniz? Rafınızdaki kitaplar hesabınıza özel olarak cihazda korunacaktır.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Vazgeç'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Çıkış Yap'),
                          ),
                        ],
                      ),
                    );
                    if (onay == true) {
                      await onCikisYap();
                    }
                  },
                  icon: Icon(
                    Icons.logout_rounded,
                    color: tema.colorScheme.error,
                  ),
                  label: Text(
                    'Çıkış Yap',
                    style: TextStyle(
                      color: tema.colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    side: BorderSide(
                      color: tema.colorScheme.error.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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

class _OzetKutu extends StatelessWidget {
  const _OzetKutu({
    required this.baslik,
    required this.deger,
    required this.ikon,
    required this.renk,
  });

  final String baslik;
  final String deger;
  final IconData ikon;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: renk, size: 24),
            const SizedBox(height: 8),
            Text(
              deger,
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(baslik, style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
