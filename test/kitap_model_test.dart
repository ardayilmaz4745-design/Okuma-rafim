import 'package:flutter_test/flutter_test.dart';
import 'package:okuma_rafim/models/kitap.dart';

void main() {
  group('Kitap.fromJson (Open Library)', () {
    test('API alanlarini modele dogru donusturur', () {
      final kitap = Kitap.fromJson({
        'key': '/works/OL45883W',
        'title': 'Dune',
        'author_name': ['Frank Herbert'],
        'cover_i': 123,
        'number_of_pages_median': 412,
        'first_publish_year': 1965,
        'subject': ['Science Fiction', 'Desert planets'],
      });

      expect(kitap.id, 'OL45883W');
      expect(kitap.baslik, 'Dune');
      expect(kitap.yazar, 'Frank Herbert');
      expect(kitap.sayfaSayisi, 412);
      expect(kitap.tur, 'Bilim Kurgu');
      expect(kitap.yayinYili, 1965);
      expect(kitap.kapakUrl, 'https://covers.openlibrary.org/b/id/123-M.jpg');
    });

    test('eksik alanlar icin varsayilan degerler kullanilir', () {
      final kitap = Kitap.fromJson({'key': '/works/OL1W', 'title': 'Adsiz'});

      expect(kitap.yazar, 'Bilinmeyen Yazar');
      expect(kitap.sayfaSayisi, 240);
      expect(kitap.tur, 'Roman');
      expect(kitap.kapakUrl, isNull);
    });

    test('toJson ve fromJson birbirini tamamlar', () {
      final ilk = Kitap.fromJson({
        'key': '/works/OL2W',
        'title': 'Felsefe Kitabi',
        'author_name': ['Yazar'],
        'subject': ['Philosophy'],
        'number_of_pages_median': 150,
      });
      final ikinci = Kitap.fromJson(ilk.toJson());

      expect(ikinci.id, ilk.id);
      expect(ikinci.baslik, ilk.baslik);
      expect(ikinci.tur, 'Felsefe');
      expect(ikinci.sayfaSayisi, 150);
    });
  });
}
