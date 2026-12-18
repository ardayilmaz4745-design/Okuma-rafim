import 'kitap.dart';

class RafKaydi {
  const RafKaydi({
    required this.kitap,
    this.durum = OkumaDurumu.okunacak,
    this.okunanSayfa = 0,
    required this.eklenmeTarihi,
  });

  final Kitap kitap;
  final OkumaDurumu durum;
  final int okunanSayfa;
  final DateTime eklenmeTarihi;

  double get ilerlemeOrani {
    if (kitap.sayfaSayisi <= 0) return 0.0;
    return (okunanSayfa / kitap.sayfaSayisi).clamp(0.0, 1.0);
  }

  int get ilerlemeYuzdesi => (ilerlemeOrani * 100).round();

  RafKaydi copyWith({
    Kitap? kitap,
    OkumaDurumu? durum,
    int? okunanSayfa,
    DateTime? eklenmeTarihi,
  }) {
    return RafKaydi(
      kitap: kitap ?? this.kitap,
      durum: durum ?? this.durum,
      okunanSayfa: okunanSayfa ?? this.okunanSayfa,
      eklenmeTarihi: eklenmeTarihi ?? this.eklenmeTarihi,
    );
  }

  factory RafKaydi.fromJson(Map<String, dynamic> json) {
    final kitapJson =
        json['kitap'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final kitap = Kitap.fromJson(kitapJson);
    final okunan = json['okunanSayfa'] is int ? json['okunanSayfa'] as int : 0;

    return RafKaydi(
      kitap: kitap,
      durum: OkumaDurumu.fromName(json['durum']?.toString()),
      okunanSayfa: okunan.clamp(0, kitap.sayfaSayisi),
      eklenmeTarihi:
          DateTime.tryParse(json['eklenmeTarihi']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kitap': kitap.toJson(),
      'durum': durum.name,
      'okunanSayfa': okunanSayfa,
      'eklenmeTarihi': eklenmeTarihi.toIso8601String(),
    };
  }
}
