import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../models/kitap.dart';
import '../services/kitap_api_service.dart';
import '../widgets/bos_durum_gorunumu.dart';
import '../widgets/kitap_karti.dart';
import 'kitap_detay_ekrani.dart';

class KesfetEkrani extends StatefulWidget {
  const KesfetEkrani({
    super.key,
    required this.raftakiKitapIdleri,
    required this.onRafDegistir,
    this.apiService,
  });

  final Set<String> raftakiKitapIdleri;
  final ValueChanged<Kitap> onRafDegistir;
  final KitapApiService? apiService;

  @override
  State<KesfetEkrani> createState() => _KesfetEkraniState();
}

class _KesfetEkraniState extends State<KesfetEkrani> {
  late final KitapApiService _apiService;
  final _aramaKontrolcusu = TextEditingController();

  List<Kitap> _tumKitaplar = [];
  bool _yukleniyor = true;
  String? _hataMesaji;
  String _aramaMetni = '';
  String _seciliTur = 'Tümü';

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? KitapApiService();
    _kitaplariYukle();
  }

  @override
  void dispose() {
    _aramaKontrolcusu.dispose();
    super.dispose();
  }

  Future<void> _kitaplariYukle({String? uzakSorgu}) async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final gelen = await _apiService.kitaplariGetir(aramaSorgusu: uzakSorgu);
      if (!mounted) return;
      setState(() {
        _tumKitaplar = gelen;
        _yukleniyor = false;
      });
    } on KitapApiHatasi catch (e) {
      if (!mounted) return;
      setState(() {
        _hataMesaji = e.mesaj;
        _yukleniyor = false;
      });
    }
  }

  List<Kitap> get _filtrelenmisKitaplar {
    final sorgu = _aramaMetni.trim().toLowerCase();
    return _tumKitaplar.where((kitap) {
      final turEslesiyor = _seciliTur == 'Tümü' || kitap.tur == _seciliTur;
      final aramaEslesiyor =
          sorgu.isEmpty ||
          kitap.baslik.toLowerCase().contains(sorgu) ||
          kitap.yazar.toLowerCase().contains(sorgu);
      return turEslesiyor && aramaEslesiyor;
    }).toList();
  }

  Future<void> _detayaGit(Kitap kitap) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => KitapDetayEkrani(
          kitap: kitap,
          baslangictaRaftaMi: widget.raftakiKitapIdleri.contains(kitap.id),
          onRafDurumuDegistir: () => widget.onRafDegistir(kitap),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _filtreleriTemizle() {
    _aramaKontrolcusu.clear();
    setState(() {
      _aramaMetni = '';
      _seciliTur = 'Tümü';
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final liste = _filtrelenmisKitaplar;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitap Keşfet'),
        actions: [
          IconButton(
            tooltip: 'Listeyi yenile',
            onPressed: _yukleniyor ? null : () => _kitaplariYukle(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _aramaKontrolcusu,
              textInputAction: TextInputAction.search,
              onChanged: (deger) => setState(() => _aramaMetni = deger),
              onSubmitted: (deger) {
                if (deger.trim().isNotEmpty) {
                  _kitaplariYukle(uzakSorgu: deger.trim());
                }
              },
              decoration: InputDecoration(
                hintText: 'Başlık veya yazar ara...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _aramaMetni.isNotEmpty
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Open Library\'de ara',
                            icon: const Icon(Icons.travel_explore_rounded),
                            onPressed: () =>
                                _kitaplariYukle(uzakSorgu: _aramaMetni.trim()),
                          ),
                          IconButton(
                            tooltip: 'Aramayı temizle',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _aramaKontrolcusu.clear();
                              setState(() => _aramaMetni = '');
                            },
                          ),
                        ],
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.kitapTurleri.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, indeks) {
                final tur = AppConstants.kitapTurleri[indeks];
                final secili = _seciliTur == tur;
                return FilterChip(
                  label: Text(tur),
                  selected: secili,
                  onSelected: (_) => setState(() => _seciliTur = tur),
                  selectedColor: tema.colorScheme.primary.withValues(
                    alpha: 0.18,
                  ),
                  checkmarkColor: tema.colorScheme.primary,
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _govdeOlustur(liste)),
        ],
      ),
    );
  }

  Widget _govdeOlustur(List<Kitap> liste) {
    if (_yukleniyor) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Kitaplar Open Library\'den yükleniyor...'),
            ],
          ),
        ),
      );
    }

    if (_hataMesaji != null) {
      return BosDurumGorunumu(
        ikon: Icons.cloud_off_rounded,
        baslik: 'Bağlantı Sorunu',
        aciklama: _hataMesaji!,
        butonMetni: 'Tekrar Dene',
        onButonTiklandi: () => _kitaplariYukle(),
      );
    }

    if (liste.isEmpty) {
      return BosDurumGorunumu(
        ikon: Icons.search_off_rounded,
        baslik: 'Sonuç Bulunamadı',
        aciklama: 'Arama veya tür filtrenize uygun kitap bulunamadı. Farklı bir anahtar kelime deneyebilir ya da filtreleri temizleyebilirsiniz.',
        butonMetni: 'Filtreleri Temizle',
        onButonTiklandi: _filtreleriTemizle,
      );
    }

    return LayoutBuilder(
      builder: (context, kisitlar) {
        final genisEkran = kisitlar.maxWidth >= 680;
        if (genisEkran) {
          return RefreshIndicator(
            onRefresh: () => _kitaplariYukle(),
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 4,
                mainAxisExtent: 176,
              ),
              itemCount: liste.length,
              itemBuilder: (context, indeks) {
                final kitap = liste[indeks];
                return KitapKarti(
                  kitap: kitap,
                  raftaMi: widget.raftakiKitapIdleri.contains(kitap.id),
                  onTap: () => _detayaGit(kitap),
                );
              },
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => _kitaplariYukle(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: liste.length,
            itemBuilder: (context, indeks) {
              final kitap = liste[indeks];
              return KitapKarti(
                kitap: kitap,
                raftaMi: widget.raftakiKitapIdleri.contains(kitap.id),
                onTap: () => _detayaGit(kitap),
              );
            },
          ),
        );
      },
    );
  }
}
