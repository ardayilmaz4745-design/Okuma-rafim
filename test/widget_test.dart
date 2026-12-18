import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_rafim/main.dart';
import 'package:okuma_rafim/models/kitap.dart';
import 'package:okuma_rafim/models/kullanici_profil.dart';
import 'package:okuma_rafim/models/raf_kaydi.dart';
import 'package:okuma_rafim/screens/ana_iskelet_ekrani.dart';
import 'package:okuma_rafim/screens/giris_kayit_ekrani.dart';
import 'package:okuma_rafim/screens/kesfet_ekrani.dart';
import 'package:okuma_rafim/screens/kitap_detay_ekrani.dart';
import 'package:okuma_rafim/screens/okuma_istatistikleri_ekrani.dart';
import 'package:okuma_rafim/screens/profil_ayarlar_ekrani.dart';
import 'package:okuma_rafim/screens/rafim_ekrani.dart';
import 'package:okuma_rafim/services/kitap_api_service.dart';
import 'package:okuma_rafim/services/yerel_depolama_service.dart';
import 'package:okuma_rafim/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SahteKitapApiService extends KitapApiService {
  _SahteKitapApiService(this._kitaplar);

  final List<Kitap> _kitaplar;

  @override
  Future<List<Kitap>> kitaplariGetir({String? aramaSorgusu}) async => _kitaplar;
}

const _ornekKitaplar = [
  Kitap(
    id: 'ol1',
    baslik: 'Suç ve Ceza: Genişletilmiş Özel Baskı',
    yazar: 'Fyodor Mihayloviç Dostoyevski',
    tur: 'Klasik',
    sayfaSayisi: 672,
    aciklama: 'Raskolnikov\'un vicdan muhasebesini konu alan klasik roman.',
    yayinYili: 1866,
  ),
  Kitap(
    id: 'ol2',
    baslik: 'Dune Çöl Gezegeni',
    yazar: 'Frank Herbert',
    tur: 'Bilim Kurgu',
    sayfaSayisi: 512,
    aciklama: 'Arrakis gezegeninde geçen epik bilim kurgu başyapıtı.',
    yayinYili: 1965,
  ),
];

const _profilA = KullaniciProfil(
  uid: 'uid_a',
  adSoyad: 'Arda Yılmaz Uzun İsimli Okuyucu',
  eposta: 'arda.yilmaz.uzun@ornekeposta.com',
  aylikHedef: 'Ayda 4+ kitap',
);

const _profilB = KullaniciProfil(
  uid: 'uid_b',
  adSoyad: 'Zeynep Kaya',
  eposta: 'zeynep@ornek.com',
  aylikHedef: 'Ayda 2 kitap',
);

void main() {
  testWidgets(
    'Giriş/Kayıt ekranı form doğrulama ve SnackBar geri bildirimini test eder',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(home: GirisKayitEkrani(onBasariliGiris: (_) {})),
      );

      expect(find.byType(DropdownButton<String>), findsOneWidget);
      expect(find.byType(Checkbox), findsOneWidget);

      await tester.ensureVisible(find.text('Kayıt Ol ve Başla'));
      await tester.tap(find.text('Kayıt Ol ve Başla'));
      await tester.pump();

      expect(find.text('Lütfen adınızı ve soyadınızı girin.'), findsOneWidget);
      expect(find.text('Lütfen e-posta adresinizi girin.'), findsOneWidget);
      expect(find.text('Lütfen parolanızı girin.'), findsOneWidget);
      expect(
        find.text('Lütfen formdaki hatalı alanları düzeltin.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'KitapDetayEkrani Rafıma Ekle butonunu setState ile anında günceller',
    (WidgetTester tester) async {
      const kitap = Kitap(
        id: 'ol1',
        baslik: 'Suç ve Ceza',
        yazar: 'Fyodor Dostoyevski',
        tur: 'Klasik',
        sayfaSayisi: 672,
        aciklama: 'Raskolnikov\'un vicdan muhasebesini konu alan klasik roman.',
      );

      bool callbackCagrildi = false;

      await tester.pumpWidget(
        MaterialApp(
          home: KitapDetayEkrani(
            kitap: kitap,
            baslangictaRaftaMi: false,
            onRafDurumuDegistir: () {
              callbackCagrildi = true;
            },
          ),
        ),
      );

      expect(find.text('Rafıma Ekle'), findsOneWidget);
      expect(find.text('Suç ve Ceza'), findsAtLeastNWidgets(1));

      await tester.ensureVisible(find.text('Rafıma Ekle'));
      await tester.tap(find.text('Rafıma Ekle'));
      await tester.pump();

      expect(callbackCagrildi, isTrue);
      expect(find.text('Rafımdan Çıkar'), findsOneWidget);
      expect(find.text('"Suç ve Ceza" rafınıza eklendi.'), findsOneWidget);
    },
  );

  testWidgets('RafimEkrani boş raf durumunda bilgilendirici ekran gösterir', (
    WidgetTester tester,
  ) async {
    bool kesfetTiklandi = false;

    await tester.pumpWidget(
      MaterialApp(
        home: RafimEkrani(
          rafKayitlari: const <RafKaydi>[],
          onDurumGuncelle: (_, _) {},
          onSayfaGuncelle: (_, _) {},
          onKitapKaldir: (_) {},
          onKesfeteGit: () => kesfetTiklandi = true,
        ),
      ),
    );

    expect(find.text('Rafınız Henüz Boş'), findsOneWidget);
    await tester.tap(find.text('Kitap Keşfet'));
    expect(kesfetTiklandi, isTrue);
  });

  testWidgets(
    'Küçük ekranda (320x568, 1.2x metin ölçeği) tüm ekranlar taşma olmadan çizilir',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final rafKayitlari = [
        RafKaydi(
          kitap: _ornekKitaplar[0],
          durum: OkumaDurumu.okunuyor,
          okunanSayfa: 120,
          eklenmeTarihi: DateTime(2026, 12, 1),
        ),
        RafKaydi(
          kitap: _ornekKitaplar[1],
          durum: OkumaDurumu.okundu,
          okunanSayfa: 512,
          eklenmeTarihi: DateTime(2026, 12, 2),
        ),
      ];

      Future<void> ekraniKontrolEt(Widget ekran) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.acikTema(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.2)),
              child: child!,
            ),
            home: ekran,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await ekraniKontrolEt(GirisKayitEkrani(onBasariliGiris: (_) {}));
      await ekraniKontrolEt(
        KesfetEkrani(
          raftakiKitapIdleri: const {'ol1'},
          onRafDegistir: (_) {},
          apiService: _SahteKitapApiService(_ornekKitaplar),
        ),
      );
      await ekraniKontrolEt(
        KitapDetayEkrani(
          kitap: _ornekKitaplar[0],
          baslangictaRaftaMi: false,
          onRafDurumuDegistir: () {},
        ),
      );
      await ekraniKontrolEt(
        RafimEkrani(
          rafKayitlari: rafKayitlari,
          onDurumGuncelle: (_, _) {},
          onSayfaGuncelle: (_, _) {},
          onKitapKaldir: (_) {},
          onKesfeteGit: () {},
        ),
      );
      await ekraniKontrolEt(
        ProfilAyarlarEkrani(
          profil: _profilA,
          rafKayitlari: rafKayitlari,
          koyuTema: false,
          onTemaDegistir: (_) {},
          onCikisYap: () async {},
        ),
      );
      await ekraniKontrolEt(
        OkumaIstatistikleriEkrani(
          profil: _profilA,
          rafKayitlari: rafKayitlari,
        ),
      );
    },
  );

  testWidgets(
    'Uygulama kapatılıp açıldığında koyu tema ve kullanıcıya özel raf korunur',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final api = _SahteKitapApiService(_ornekKitaplar);

      bool koyuTema = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.acikTema(),
              darkTheme: AppTheme.koyuTema(),
              themeMode: koyuTema ? ThemeMode.dark : ThemeMode.light,
              home: AnaIskeletEkrani(
                key: ValueKey(_profilA.uid),
                profil: _profilA,
                koyuTema: koyuTema,
                apiService: api,
                onTemaDegistir: (deger) async {
                  setState(() => koyuTema = deger);
                  await YerelDepolamaService.koyuTemaKaydet(deger);
                },
                onCikisYap: () async {},
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // İlk kitabı aç ve rafa ekle
      await tester.tap(find.text(_ornekKitaplar[0].baslik).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Rafıma Ekle'));
      await tester.tap(find.text('Rafıma Ekle'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Geri dön'));
      await tester.pumpAndSettle();

      // Profil sekmesinde koyu temayı aç
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      // Uygulamayı kapatıp yeniden açma simülasyonu
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      final kayitliTema = await YerelDepolamaService.koyuTemaGetir();
      expect(kayitliTema, isTrue);

      await tester.pumpWidget(
        OkumaRafimApp(
          baslangicKoyuTema: kayitliTema,
          baslangicProfil: _profilA,
          apiService: api,
        ),
      );
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      // Rafım sekmesinde eklenen kitabın korunduğunu doğrula
      await tester.tap(find.text('Rafım'));
      await tester.pumpAndSettle();
      expect(find.text(_ornekKitaplar[0].baslik), findsAtLeastNWidgets(1));

      // Farklı bir kullanıcıyla açıldığında rafın ayrı olduğunu doğrula
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.acikTema(),
          home: AnaIskeletEkrani(
            key: ValueKey(_profilB.uid),
            profil: _profilB,
            koyuTema: false,
            apiService: api,
            onTemaDegistir: (_) {},
            onCikisYap: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rafım'));
      await tester.pumpAndSettle();
      expect(find.text('Rafınız Henüz Boş'), findsOneWidget);
    },
  );
}
