import '../config/app_constants.dart';

class KullaniciProfil {
  const KullaniciProfil({
    required this.uid,
    required this.adSoyad,
    required this.eposta,
    required this.aylikHedef,
  });

  final String uid;
  final String adSoyad;
  final String eposta;
  final String aylikHedef;

  int get hedefKitapSayisi => AppConstants.hedefKitapSayisi(aylikHedef);

  KullaniciProfil copyWith({
    String? uid,
    String? adSoyad,
    String? eposta,
    String? aylikHedef,
  }) {
    return KullaniciProfil(
      uid: uid ?? this.uid,
      adSoyad: adSoyad ?? this.adSoyad,
      eposta: eposta ?? this.eposta,
      aylikHedef: aylikHedef ?? this.aylikHedef,
    );
  }

  factory KullaniciProfil.fromJson(Map<String, dynamic> json) {
    return KullaniciProfil(
      uid: (json['uid'] ?? '').toString(),
      adSoyad: (json['adSoyad'] ?? 'Okuyucu').toString(),
      eposta: (json['eposta'] ?? '').toString(),
      aylikHedef:
          (json['aylikHedef'] ?? AppConstants.aylikHedefSecenekleri.first)
              .toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'adSoyad': adSoyad,
      'eposta': eposta,
      'aylikHedef': aylikHedef,
    };
  }
}
