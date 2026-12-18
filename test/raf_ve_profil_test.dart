import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_rafim/models/kitap.dart';
import 'package:okuma_rafim/models/kullanici_profil.dart';
import 'package:okuma_rafim/models/raf_kaydi.dart';
import 'package:okuma_rafim/services/yerel_depolama_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _ornekKitap = Kitap(
  id: 'OL1W',
  baslik: 'Ornek Kitap',
  yazar: 'Ornek Yazar',
  tur: 'Roman',
  sayfaSayisi: 200,
  aciklama: 'Aciklama',
);

const _ikinciKitap = Kitap(
  id: 'OL2W',
  baslik: 'Ikinci Kitap',
  yazar: 'Baska Yazar',
  tur: 'Bilim Kurgu',
  sayfaSayisi: 350,
  aciklama: 'Ikinci aciklama',
);

void main() {
  group('RafKaydi', () {
    test('ilerleme orani ve yuzdesi dogru hesaplanir', () {
      final kayit = RafKaydi(
        kitap: _ornekKitap,
        durum: OkumaDurumu.okunuyor,
        okunanSayfa: 50,
        eklenmeTarihi: DateTime(2026, 12, 1),
      );

      expect(kayit.ilerlemeOrani, 0.25);
      expect(kayit.ilerlemeYuzdesi, 25);
    });

    test('JSON donusumunde sayfa sayisi kitap sinirina cekilir', () {
      final kayit = RafKaydi.fromJson({
        'kitap': _ornekKitap.toJson(),
        'durum': 'okundu',
        'okunanSayfa': 999,
        'eklenmeTarihi': '2026-12-01T10:00:00.000',
      });

      expect(kayit.okunanSayfa, 200);
      expect(kayit.durum, OkumaDurumu.okundu);
      expect(kayit.kitap.id, 'OL1W');
    });
  });

  group('KullaniciProfil', () {
    test('aylik hedef metninden kitap sayisi uretilir', () {
      KullaniciProfil profilOlustur(String hedef) => KullaniciProfil(
        uid: 'u1',
        adSoyad: 'Arda Yilmaz',
        eposta: 'arda@ornek.com',
        aylikHedef: hedef,
      );

      expect(profilOlustur('Ayda 1 kitap').hedefKitapSayisi, 1);
      expect(profilOlustur('Ayda 2 kitap').hedefKitapSayisi, 2);
      expect(profilOlustur('Ayda 4+ kitap').hedefKitapSayisi, 4);
    });
  });

  group('YerelDepolamaService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('raf kayitlari kullanici kimligine gore izole edilir', () async {
      final kayitA = RafKaydi(
        kitap: _ornekKitap,
        durum: OkumaDurumu.okunuyor,
        okunanSayfa: 80,
        eklenmeTarihi: DateTime(2026, 12, 10),
      );
      final kayitB = RafKaydi(
        kitap: _ikinciKitap,
        durum: OkumaDurumu.okundu,
        okunanSayfa: 350,
        eklenmeTarihi: DateTime(2026, 12, 11),
      );

      await YerelDepolamaService.rafKayitlariniKaydet([
        kayitA,
      ], kullaniciId: 'kullanici_a');

      final rafBBaslangic = await YerelDepolamaService.rafKayitlariniGetir(
        kullaniciId: 'kullanici_b',
      );
      expect(rafBBaslangic, isEmpty);

      await YerelDepolamaService.rafKayitlariniKaydet([
        kayitB,
      ], kullaniciId: 'kullanici_b');

      final rafA = await YerelDepolamaService.rafKayitlariniGetir(
        kullaniciId: 'kullanici_a',
      );
      final rafB = await YerelDepolamaService.rafKayitlariniGetir(
        kullaniciId: 'kullanici_b',
      );

      expect(rafA.length, 1);
      expect(rafA.first.kitap.id, 'OL1W');
      expect(rafA.first.okunanSayfa, 80);

      expect(rafB.length, 1);
      expect(rafB.first.kitap.id, 'OL2W');
      expect(rafB.first.durum, OkumaDurumu.okundu);
    });

    test(
      'eski ortak raf verisi ilk kullaniciya aktarilir ve ikinci kullaniciya sizmaz',
      () async {
        final eskiKayit = RafKaydi(
          kitap: _ornekKitap,
          durum: OkumaDurumu.okunacak,
          okunanSayfa: 0,
          eklenmeTarihi: DateTime(2026, 12, 1),
        );
        SharedPreferences.setMockInitialValues(<String, Object>{
          'raf_kitap_kimlikleri': [_ornekKitap.id],
          'raf_kayitlari_json': [jsonEncode(eskiKayit.toJson())],
        });

        final rafA = await YerelDepolamaService.rafKayitlariniGetir(
          kullaniciId: 'kullanici_a',
        );
        final rafB = await YerelDepolamaService.rafKayitlariniGetir(
          kullaniciId: 'kullanici_b',
        );

        expect(rafA.length, 1);
        expect(rafA.first.kitap.id, 'OL1W');
        expect(rafB, isEmpty);
      },
    );

    test('koyu tema tercihi kalici olarak saklanir', () async {
      expect(await YerelDepolamaService.koyuTemaGetir(), isFalse);
      await YerelDepolamaService.koyuTemaKaydet(true);
      expect(await YerelDepolamaService.koyuTemaGetir(), isTrue);
    });
  });
}
