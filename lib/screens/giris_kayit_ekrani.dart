import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../models/kullanici_profil.dart';
import '../services/auth_service.dart';

class GirisKayitEkrani extends StatefulWidget {
  const GirisKayitEkrani({
    super.key,
    required this.onBasariliGiris,
    this.kayitIsleyici,
    this.girisIsleyici,
  });

  final ValueChanged<KullaniciProfil> onBasariliGiris;

  final Future<KullaniciProfil> Function({
    required String adSoyad,
    required String eposta,
    required String parola,
    required String aylikHedef,
  })?
  kayitIsleyici;

  final Future<KullaniciProfil> Function({
    required String eposta,
    required String parola,
  })?
  girisIsleyici;

  @override
  State<GirisKayitEkrani> createState() => _GirisKayitEkraniState();
}

class _GirisKayitEkraniState extends State<GirisKayitEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _adSoyadKontrolcusu = TextEditingController();
  final _epostaKontrolcusu = TextEditingController();
  final _parolaKontrolcusu = TextEditingController();

  bool _kayitModu = true;
  bool _parolaGizli = true;
  bool _kosullarKabul = false;
  bool _yukleniyor = false;
  String _seciliHedef = AppConstants.aylikHedefSecenekleri.first;

  @override
  void dispose() {
    _adSoyadKontrolcusu.dispose();
    _epostaKontrolcusu.dispose();
    _parolaKontrolcusu.dispose();
    super.dispose();
  }

  String? _adSoyadDogrula(String? deger) {
    if (!_kayitModu) return null;
    final temiz = deger?.trim() ?? '';
    if (temiz.isEmpty) {
      return 'Lütfen adınızı ve soyadınızı girin.';
    }
    if (temiz.length < 3) {
      return 'Ad soyad en az 3 karakter olmalıdır.';
    }
    return null;
  }

  String? _epostaDogrula(String? deger) {
    final temiz = deger?.trim() ?? '';
    if (temiz.isEmpty) {
      return 'Lütfen e-posta adresinizi girin.';
    }
    final epostaDeseni = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,}$');
    if (!epostaDeseni.hasMatch(temiz)) {
      return 'Geçerli bir e-posta adresi girin (ör. ad@ornek.com).';
    }
    return null;
  }

  String? _parolaDogrula(String? deger) {
    final parola = deger ?? '';
    if (parola.isEmpty) {
      return 'Lütfen parolanızı girin.';
    }
    if (parola.length < 8) {
      return 'Parola en az 8 karakter uzunluğunda olmalıdır.';
    }
    return null;
  }

  Future<void> _formuGonder() async {
    final gecerli = _formAnahtari.currentState?.validate() ?? false;
    if (!gecerli) {
      _snackBarGoster('Lütfen formdaki hatalı alanları düzeltin.', hata: true);
      return;
    }

    if (_kayitModu && !_kosullarKabul) {
      _snackBarGoster(
        'Devam etmek için kullanım koşullarını kabul etmelisiniz.',
        hata: true,
      );
      return;
    }

    setState(() => _yukleniyor = true);

    try {
      final KullaniciProfil profil;
      if (_kayitModu) {
        final kayitFn = widget.kayitIsleyici ?? AuthService.kayitOl;
        profil = await kayitFn(
          adSoyad: _adSoyadKontrolcusu.text.trim(),
          eposta: _epostaKontrolcusu.text.trim(),
          parola: _parolaKontrolcusu.text,
          aylikHedef: _seciliHedef,
        );
      } else {
        final girisFn = widget.girisIsleyici ?? AuthService.girisYap;
        profil = await girisFn(
          eposta: _epostaKontrolcusu.text.trim(),
          parola: _parolaKontrolcusu.text,
        );
      }

      if (!mounted) return;
      _snackBarGoster(
        _kayitModu
            ? 'Hoş geldiniz ${profil.adSoyad}! Hesabınız oluşturuldu.'
            : 'Tekrar hoş geldiniz ${profil.adSoyad}!',
      );
      widget.onBasariliGiris(profil);
    } on KimlikHatasi catch (e) {
      if (!mounted) return;
      _snackBarGoster(e.mesaj, hata: true);
    } catch (_) {
      if (!mounted) return;
      _snackBarGoster(
        'İşlem sırasında beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.',
        hata: true,
      );
    } finally {
      if (mounted) {
        setState(() => _yukleniyor = false);
      }
    }
  }

  void _snackBarGoster(String mesaj, {bool hata = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(mesaj),
        backgroundColor: hata ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final darEkran = MediaQuery.sizeOf(context).width < 360;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: darEkran ? 12 : 20,
              vertical: 20,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _UstBaslik(tema: tema),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(darEkran ? 14 : 20),
                      child: Form(
                        key: _formAnahtari,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment<bool>(
                                  value: true,
                                  label: Text(
                                    'Kayıt Ol',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  icon: Icon(Icons.person_add_alt_1_rounded),
                                ),
                                ButtonSegment<bool>(
                                  value: false,
                                  label: Text(
                                    'Giriş Yap',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  icon: Icon(Icons.login_rounded),
                                ),
                              ],
                              selected: {_kayitModu},
                              onSelectionChanged: _yukleniyor
                                  ? null
                                  : (secim) {
                                      setState(() {
                                        _kayitModu = secim.first;
                                        _formAnahtari.currentState?.reset();
                                      });
                                    },
                            ),
                            const SizedBox(height: 20),
                            if (_kayitModu) ...[
                              TextFormField(
                                controller: _adSoyadKontrolcusu,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Ad Soyad',
                                  hintText: 'Örn. Ayşe Demir',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                ),
                                validator: _adSoyadDogrula,
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _epostaKontrolcusu,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'E-posta',
                                hintText: 'ornek@posta.com',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: _epostaDogrula,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _parolaKontrolcusu,
                              obscureText: _parolaGizli,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                labelText: 'Parola',
                                hintText: 'En az 8 karakter',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _parolaGizli
                                      ? 'Parolayı göster'
                                      : 'Parolayı gizle',
                                  onPressed: () {
                                    setState(
                                      () => _parolaGizli = !_parolaGizli,
                                    );
                                  },
                                  icon: Icon(
                                    _parolaGizli
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: _parolaDogrula,
                            ),
                            if (_kayitModu) ...[
                              const SizedBox(height: 14),
                              InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Aylık Okuma Hedefi',
                                  prefixIcon: Icon(Icons.flag_outlined),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _seciliHedef,
                                    isExpanded: true,
                                    isDense: true,
                                    items: AppConstants.aylikHedefSecenekleri
                                        .map(
                                          (hedef) => DropdownMenuItem<String>(
                                            value: hedef,
                                            child: Text(hedef),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _yukleniyor
                                        ? null
                                        : (yeniDeger) {
                                            if (yeniDeger != null) {
                                              setState(
                                                () => _seciliHedef = yeniDeger,
                                              );
                                            }
                                          },
                                  ),
                                ),
                              ),
                            ],
                            if (_kayitModu) ...[
                            const SizedBox(height: 14),
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _yukleniyor
                                  ? null
                                  : () {
                                      setState(
                                        () => _kosullarKabul = !_kosullarKabul,
                                      );
                                    },
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: _kosullarKabul,
                                    onChanged: _yukleniyor
                                        ? null
                                        : (deger) {
                                            setState(
                                              () => _kosullarKabul =
                                                  deger ?? false,
                                            );
                                          },
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Kullanım koşullarını ve okuma verilerimin saklanmasını kabul ediyorum.',
                                      style: tema.textTheme.bodySmall?.copyWith(
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ],
                            const SizedBox(height: 18),
                            ElevatedButton(
                              onPressed: _yukleniyor ? null : _formuGonder,
                              child: _yukleniyor
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _kayitModu
                                          ? 'Kayıt Ol ve Başla'
                                          : 'Giriş Yap',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UstBaslik extends StatelessWidget {
  const _UstBaslik({required this.tema});

  final ThemeData tema;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tema.colorScheme.primary, tema.colorScheme.secondary],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: tema.colorScheme.primary.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.auto_stories_rounded,
            size: 38,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          AppConstants.uygulamaAdi,
          textAlign: TextAlign.center,
          style: tema.textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          AppConstants.uygulamaAltBaslik,
          textAlign: TextAlign.center,
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }
}
