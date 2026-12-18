import 'package:flutter/material.dart';

import '../models/kitap.dart';
import '../models/kullanici_profil.dart';
import '../models/raf_kaydi.dart';
import '../services/kitap_api_service.dart';
import '../services/yerel_depolama_service.dart';
import 'kesfet_ekrani.dart';
import 'profil_ayarlar_ekrani.dart';
import 'rafim_ekrani.dart';

class AnaIskeletEkrani extends StatefulWidget {
  const AnaIskeletEkrani({
    super.key,
    required this.profil,
    required this.koyuTema,
    required this.onTemaDegistir,
    required this.onCikisYap,
    this.apiService,
  });

  final KullaniciProfil profil;
  final bool koyuTema;
  final ValueChanged<bool> onTemaDegistir;
  final Future<void> Function() onCikisYap;
  final KitapApiService? apiService;

  @override
  State<AnaIskeletEkrani> createState() => _AnaIskeletEkraniState();
}

class _AnaIskeletEkraniState extends State<AnaIskeletEkrani> {
  int _seciliSekme = 0;
  List<RafKaydi> _rafKayitlari = [];
  int _yuklemeSurumu = 0;

  @override
  void initState() {
    super.initState();
    _yerelRafiYukle();
  }

  @override
  void didUpdateWidget(covariant AnaIskeletEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profil.uid != widget.profil.uid) {
      _rafKayitlari = [];
      _yerelRafiYukle();
    }
  }

  Future<void> _yerelRafiYukle() async {
    final mevcutSurum = ++_yuklemeSurumu;
    final kayitlar = await YerelDepolamaService.rafKayitlariniGetir(
      kullaniciId: widget.profil.uid,
    );
    if (!mounted || mevcutSurum != _yuklemeSurumu) return;
    setState(() {
      _rafKayitlari = kayitlar;
    });
  }

  Future<void> _rafiKaydet() async {
    await YerelDepolamaService.rafKayitlariniKaydet(
      _rafKayitlari,
      kullaniciId: widget.profil.uid,
    );
  }

  void _rafDurumunuDegistir(Kitap kitap) {
    setState(() {
      final indeks = _rafKayitlari.indexWhere((k) => k.kitap.id == kitap.id);
      if (indeks >= 0) {
        _rafKayitlari.removeAt(indeks);
      } else {
        _rafKayitlari.insert(
          0,
          RafKaydi(
            kitap: kitap,
            durum: OkumaDurumu.okunacak,
            okunanSayfa: 0,
            eklenmeTarihi: DateTime.now(),
          ),
        );
      }
    });
    _rafiKaydet();
  }

  void _okumaDurumuGuncelle(String kitapId, OkumaDurumu yeniDurum) {
    setState(() {
      final indeks = _rafKayitlari.indexWhere((k) => k.kitap.id == kitapId);
      if (indeks < 0) return;
      final mevcut = _rafKayitlari[indeks];
      int guncelSayfa = mevcut.okunanSayfa;
      if (yeniDurum == OkumaDurumu.okundu) {
        guncelSayfa = mevcut.kitap.sayfaSayisi;
      } else if (yeniDurum == OkumaDurumu.okunacak) {
        guncelSayfa = 0;
      } else if (yeniDurum == OkumaDurumu.okunuyor && guncelSayfa == 0) {
        guncelSayfa = 1;
      }

      _rafKayitlari[indeks] = mevcut.copyWith(
        durum: yeniDurum,
        okunanSayfa: guncelSayfa,
      );
    });
    _rafiKaydet();
  }

  void _okunanSayfaGuncelle(String kitapId, int yeniSayfa) {
    setState(() {
      final indeks = _rafKayitlari.indexWhere((k) => k.kitap.id == kitapId);
      if (indeks < 0) return;
      final mevcut = _rafKayitlari[indeks];
      final sinirliSayfa = yeniSayfa.clamp(0, mevcut.kitap.sayfaSayisi);

      OkumaDurumu guncelDurum = mevcut.durum;
      if (sinirliSayfa >= mevcut.kitap.sayfaSayisi) {
        guncelDurum = OkumaDurumu.okundu;
      } else if (sinirliSayfa > 0) {
        guncelDurum = OkumaDurumu.okunuyor;
      } else {
        guncelDurum = OkumaDurumu.okunacak;
      }

      _rafKayitlari[indeks] = mevcut.copyWith(
        okunanSayfa: sinirliSayfa,
        durum: guncelDurum,
      );
    });
    _rafiKaydet();
  }

  @override
  Widget build(BuildContext context) {
    final raftakiIdler = _rafKayitlari.map((k) => k.kitap.id).toSet();

    final ekranlar = [
      KesfetEkrani(
        raftakiKitapIdleri: raftakiIdler,
        onRafDegistir: _rafDurumunuDegistir,
        apiService: widget.apiService,
      ),
      RafimEkrani(
        rafKayitlari: _rafKayitlari,
        onDurumGuncelle: _okumaDurumuGuncelle,
        onSayfaGuncelle: _okunanSayfaGuncelle,
        onKitapKaldir: _rafDurumunuDegistir,
        onKesfeteGit: () => setState(() => _seciliSekme = 0),
      ),
      ProfilAyarlarEkrani(
        profil: widget.profil,
        rafKayitlari: _rafKayitlari,
        koyuTema: widget.koyuTema,
        onTemaDegistir: widget.onTemaDegistir,
        onCikisYap: widget.onCikisYap,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _seciliSekme, children: ekranlar),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _seciliSekme,
        onTap: (indeks) => setState(() => _seciliSekme = indeks),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Keşfet',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: _rafKayitlari.isNotEmpty,
              label: Text('${_rafKayitlari.length}'),
              child: const Icon(Icons.bookmarks_outlined),
            ),
            activeIcon: Badge(
              isLabelVisible: _rafKayitlari.isNotEmpty,
              label: Text('${_rafKayitlari.length}'),
              child: const Icon(Icons.bookmarks_rounded),
            ),
            label: 'Rafım',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
