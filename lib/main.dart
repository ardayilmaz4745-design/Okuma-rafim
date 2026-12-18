import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'config/app_constants.dart';
import 'models/kullanici_profil.dart';
import 'screens/ana_iskelet_ekrani.dart';
import 'screens/giris_kayit_ekrani.dart';
import 'services/auth_service.dart';
import 'services/kitap_api_service.dart';
import 'services/yerel_depolama_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    await Firebase.initializeApp();
  } catch (_) {}

  final koyuTema = await YerelDepolamaService.koyuTemaGetir();
  final aktifProfil = await AuthService.aktifOturumuGetir();

  runApp(
    OkumaRafimApp(baslangicKoyuTema: koyuTema, baslangicProfil: aktifProfil),
  );
}

class OkumaRafimApp extends StatefulWidget {
  const OkumaRafimApp({
    super.key,
    this.baslangicKoyuTema = false,
    this.baslangicProfil,
    this.apiService,
  });

  final bool baslangicKoyuTema;
  final KullaniciProfil? baslangicProfil;
  final KitapApiService? apiService;

  @override
  State<OkumaRafimApp> createState() => _OkumaRafimAppState();
}

class _OkumaRafimAppState extends State<OkumaRafimApp> {
  late bool _koyuTema;
  KullaniciProfil? _aktifProfil;

  @override
  void initState() {
    super.initState();
    _koyuTema = widget.baslangicKoyuTema;
    _aktifProfil = widget.baslangicProfil;
  }

  Future<void> _temaDegistir(bool yeniDeger) async {
    setState(() => _koyuTema = yeniDeger);
    await YerelDepolamaService.koyuTemaKaydet(yeniDeger);
  }

  Future<void> _cikisYap() async {
    await AuthService.cikisYap();
    if (!mounted) return;
    setState(() => _aktifProfil = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.uygulamaAdi,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.acikTema(),
      darkTheme: AppTheme.koyuTema(),
      themeMode: _koyuTema ? ThemeMode.dark : ThemeMode.light,
      home: _aktifProfil == null
          ? GirisKayitEkrani(
              onBasariliGiris: (profil) {
                setState(() => _aktifProfil = profil);
              },
            )
          : AnaIskeletEkrani(
              key: ValueKey(_aktifProfil!.uid),
              profil: _aktifProfil!,
              koyuTema: _koyuTema,
              onTemaDegistir: _temaDegistir,
              onCikisYap: _cikisYap,
              apiService: widget.apiService,
            ),
    );
  }
}
