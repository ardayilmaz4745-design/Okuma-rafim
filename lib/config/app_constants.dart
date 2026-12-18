class AppConstants {
  AppConstants._();

  static const String uygulamaAdi = 'Okuma Rafım';
  static const String uygulamaAltBaslik =
      'Kişisel Kitap Keşif ve Okuma Takip Asistanı';
  static const String dersAdi = 'Mobil Uygulama Geliştirme';

  static const String ogrenciAdSoyad = 'Arda Yılmaz';
  static const String ogrenciNumarasi = '25370601019';

  static const String openLibraryBaseUrl = 'https://openlibrary.org';

  static const List<String> aylikHedefSecenekleri = [
    'Ayda 1 kitap',
    'Ayda 2 kitap',
    'Ayda 4+ kitap',
  ];

  static const List<String> kitapTurleri = [
    'Tümü',
    'Roman',
    'Klasik',
    'Bilim Kurgu',
    'Fantastik',
    'Tarih',
    'Felsefe',
    'Bilim',
  ];

  static int hedefKitapSayisi(String secenek) {
    if (secenek.contains('4')) return 4;
    if (secenek.contains('2')) return 2;
    return 1;
  }
}
