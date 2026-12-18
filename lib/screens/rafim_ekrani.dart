import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../models/raf_kaydi.dart';
import '../widgets/bos_durum_gorunumu.dart';
import '../widgets/raf_kitap_karti.dart';
import 'kitap_detay_ekrani.dart';

class RafimEkrani extends StatefulWidget {
  const RafimEkrani({
    super.key,
    required this.rafKayitlari,
    required this.onDurumGuncelle,
    required this.onSayfaGuncelle,
    required this.onKitapKaldir,
    required this.onKesfeteGit,
  });

  final List<RafKaydi> rafKayitlari;
  final void Function(String kitapId, OkumaDurumu yeniDurum) onDurumGuncelle;
  final void Function(String kitapId, int yeniSayfa) onSayfaGuncelle;
  final ValueChanged<Kitap> onKitapKaldir;
  final VoidCallback onKesfeteGit;

  @override
  State<RafimEkrani> createState() => _RafimEkraniState();
}

class _RafimEkraniState extends State<RafimEkrani> {
  OkumaDurumu? _seciliFiltre;

  List<RafKaydi> get _filtrelenmisKayitlar {
    if (_seciliFiltre == null) return widget.rafKayitlari;
    return widget.rafKayitlari
        .where((kayit) => kayit.durum == _seciliFiltre)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final liste = _filtrelenmisKayitlar;

    return Scaffold(
      appBar: AppBar(
        title: Text('Okuma Rafım (${widget.rafKayitlari.length})'),
      ),
      body: widget.rafKayitlari.isEmpty
          ? BosDurumGorunumu(
              ikon: Icons.bookmarks_outlined,
              baslik: 'Rafınız Henüz Boş',
              aciklama: 'Okumak istediğiniz kitapları Keşfet sekmesinden inceleyip rafınıza ekleyebilirsiniz.',
              butonMetni: 'Kitap Keşfet',
              onButonTiklandi: widget.onKesfeteGit,
            )
          : Column(
              children: [
                SizedBox(
                  height: 48,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChip(
                        label: Text('Tümü (${widget.rafKayitlari.length})'),
                        selected: _seciliFiltre == null,
                        onSelected: (_) => setState(() => _seciliFiltre = null),
                      ),
                      const SizedBox(width: 8),
                      ...OkumaDurumu.values.map((durum) {
                        final sayi = widget.rafKayitlari
                            .where((k) => k.durum == durum)
                            .length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text('${durum.etiket} ($sayi)'),
                            selected: _seciliFiltre == durum,
                            selectedColor: tema.colorScheme.primary.withValues(
                              alpha: 0.18,
                            ),
                            onSelected: (_) =>
                                setState(() => _seciliFiltre = durum),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: liste.isEmpty
                      ? BosDurumGorunumu(
                          ikon: Icons.filter_list_off_rounded,
                          baslik: 'Bu Durumda Kitap Yok',
                          aciklama:
                              '"${_seciliFiltre?.etiket}" durumunda henüz kitabınız bulunmuyor.',
                          butonMetni: 'Tümünü Göster',
                          onButonTiklandi: () =>
                              setState(() => _seciliFiltre = null),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: liste.length,
                          itemBuilder: (context, indeks) {
                            final kayit = liste[indeks];
                            return RafKitapKarti(
                              kayit: kayit,
                              onDurumDegisti: (yeniDurum) {
                                widget.onDurumGuncelle(
                                  kayit.kitap.id,
                                  yeniDurum,
                                );
                              },
                              onSayfaDegisti: (yeniSayfa) {
                                widget.onSayfaGuncelle(
                                  kayit.kitap.id,
                                  yeniSayfa,
                                );
                              },
                              onKaldir: () {
                                widget.onKitapKaldir(kayit.kitap);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '"${kayit.kitap.baslik}" raftan çıkarıldı.',
                                      ),
                                    ),
                                  );
                              },
                              onDetayAc: () async {
                                await Navigator.push<void>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => KitapDetayEkrani(
                                      kitap: kayit.kitap,
                                      baslangictaRaftaMi: true,
                                      onRafDurumuDegistir: () =>
                                          widget.onKitapKaldir(kayit.kitap),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
