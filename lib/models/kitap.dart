enum OkumaDurumu {
  okunacak('Okunacak'),
  okunuyor('Okunuyor'),
  okundu('Okundu');

  const OkumaDurumu(this.etiket);

  final String etiket;

  static OkumaDurumu fromName(String? deger) {
    for (final durum in OkumaDurumu.values) {
      if (durum.name == deger || durum.etiket == deger) {
        return durum;
      }
    }
    return OkumaDurumu.okunacak;
  }
}

class Kitap {
  const Kitap({
    required this.id,
    required this.baslik,
    required this.yazar,
    required this.tur,
    required this.sayfaSayisi,
    required this.aciklama,
    this.kapakUrl,
    this.yayinYili,
  });

  final String id;
  final String baslik;
  final String yazar;
  final String tur;
  final int sayfaSayisi;
  final String aciklama;
  final String? kapakUrl;
  final int? yayinYili;

  factory Kitap.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('baslik') && json.containsKey('yazar')) {
      return Kitap(
        id: (json['id'] ?? '').toString(),
        baslik: (json['baslik'] ?? 'Adsız Kitap').toString(),
        yazar: (json['yazar'] ?? 'Bilinmeyen Yazar').toString(),
        tur: (json['tur'] ?? 'Roman').toString(),
        sayfaSayisi: _pozitifSayfa(json['sayfaSayisi']),
        aciklama: (json['aciklama'] ?? 'Açıklama bulunmuyor.').toString(),
        kapakUrl: json['kapakUrl']?.toString(),
        yayinYili: json['yayinYili'] is int ? json['yayinYili'] as int : null,
      );
    }

    final hamKey = (json['key'] ?? json['title'] ?? '').toString();
    final id = hamKey.replaceAll('/works/', '').trim();
    final baslik = (json['title'] ?? 'Adsız Kitap').toString().trim();

    final yazarlar = json['author_name'];
    final yazar = (yazarlar is List && yazarlar.isNotEmpty)
        ? yazarlar.first.toString().trim()
        : 'Bilinmeyen Yazar';

    final kapakId = json['cover_i'];
    final kapakUrl = kapakId != null
        ? 'https://covers.openlibrary.org/b/id/$kapakId-M.jpg'
        : null;

    final sayfa = _pozitifSayfa(json['number_of_pages_median']);
    final yayinYili = json['first_publish_year'] is int
        ? json['first_publish_year'] as int
        : null;

    final hamKonular = json['subject'];
    final tur = _turEslestir(hamKonular);

    final ilkCumle = json['first_sentence'];
    String aciklama;
    if (ilkCumle is List && ilkCumle.isNotEmpty) {
      aciklama = ilkCumle.first.toString().trim();
    } else if (ilkCumle is String && ilkCumle.trim().isNotEmpty) {
      aciklama = ilkCumle.trim();
    } else {
      final yilMetni = yayinYili != null
          ? '$yayinYili yılında yayımlanan '
          : '';
      aciklama =
          '$yazar tarafından kaleme alınan, $yilMetni$tur türündeki bu eser yaklaşık $sayfa sayfadan oluşmaktadır.';
    }

    return Kitap(
      id: id.isEmpty ? baslik.hashCode.toString() : id,
      baslik: baslik,
      yazar: yazar,
      tur: tur,
      sayfaSayisi: sayfa,
      aciklama: aciklama,
      kapakUrl: kapakUrl,
      yayinYili: yayinYili,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'baslik': baslik,
      'yazar': yazar,
      'tur': tur,
      'sayfaSayisi': sayfaSayisi,
      'aciklama': aciklama,
      'kapakUrl': kapakUrl,
      'yayinYili': yayinYili,
    };
  }

  static int _pozitifSayfa(dynamic deger) {
    if (deger is int && deger > 0) return deger;
    if (deger is num && deger > 0) return deger.toInt();
    return 240;
  }

  static String _turEslestir(dynamic hamKonular) {
    if (hamKonular is! List || hamKonular.isEmpty) return 'Roman';
    final birlesik = hamKonular.take(8).join(' ').toLowerCase();

    if (birlesik.contains('science fiction') ||
        birlesik.contains('sci-fi') ||
        birlesik.contains('dystopia')) {
      return 'Bilim Kurgu';
    }
    if (birlesik.contains('fantasy') || birlesik.contains('magic')) {
      return 'Fantastik';
    }
    if (birlesik.contains('classic') || birlesik.contains('literature')) {
      return 'Klasik';
    }
    if (birlesik.contains('philosophy') || birlesik.contains('ethics')) {
      return 'Felsefe';
    }
    if (birlesik.contains('history') || birlesik.contains('historical')) {
      return 'Tarih';
    }
    if (birlesik.contains('science') ||
        birlesik.contains('physics') ||
        birlesik.contains('astronomy')) {
      return 'Bilim';
    }
    return 'Roman';
  }
}
