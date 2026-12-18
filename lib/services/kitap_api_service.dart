import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_constants.dart';
import '../models/kitap.dart';

class KitapApiHatasi implements Exception {
  const KitapApiHatasi(this.mesaj);

  final String mesaj;

  @override
  String toString() => mesaj;
}

class KitapApiService {
  KitapApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _alanlar =
      'key,title,author_name,first_publish_year,number_of_pages_median,subject,cover_i,first_sentence';

  Future<List<Kitap>> kitaplariGetir({String? aramaSorgusu}) async {
    final temizSorgu = aramaSorgusu?.trim() ?? '';
    final uri = Uri.parse('${AppConstants.openLibraryBaseUrl}/search.json')
        .replace(
          queryParameters: {
            'q': temizSorgu.isEmpty
                ? 'subject:fiction OR subject:classic OR subject:science_fiction OR subject:history OR subject:philosophy'
                : temizSorgu,
            'sort': 'readinglog',
            'limit': '30',
            'fields': _alanlar,
          },
        );

    try {
      final yanit = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'OkumaRafim/1.0 (Mobil Uygulama Gelistirme Odevi)',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (yanit.statusCode != 200) {
        throw KitapApiHatasi(
          'Kitap sunucusundan beklenmeyen yanıt alındı (Kod: ${yanit.statusCode}). Lütfen daha sonra tekrar deneyin.',
        );
      }

      final cozumlenmis = jsonDecode(utf8.decode(yanit.bodyBytes));
      if (cozumlenmis is! Map<String, dynamic>) {
        throw const KitapApiHatasi(
          'Sunucudan gelen kitap verisi beklenmeyen biçimde.',
        );
      }

      final belgeler = cozumlenmis['docs'];
      if (belgeler is! List) {
        return const [];
      }

      final kitaplar = <Kitap>[];
      final gorulenIdler = <String>{};

      for (final oge in belgeler) {
        if (oge is Map<String, dynamic>) {
          final kitap = Kitap.fromJson(oge);
          if (kitap.baslik.isNotEmpty && gorulenIdler.add(kitap.id)) {
            kitaplar.add(kitap);
          }
        }
      }

      return kitaplar;
    } on TimeoutException {
      throw const KitapApiHatasi(
        'Kitap sunucusuna bağlanılırken zaman aşımı oluştu. İnternet bağlantınızı kontrol edip tekrar deneyin.',
      );
    } on SocketException {
      throw const KitapApiHatasi(
        'İnternet bağlantısı bulunamadı. Lütfen ağ ayarlarınızı kontrol edin.',
      );
    } on FormatException {
      throw const KitapApiHatasi(
        'Kitap verileri işlenirken JSON biçim hatası oluştu.',
      );
    } on KitapApiHatasi {
      rethrow;
    } catch (_) {
      throw const KitapApiHatasi(
        'Kitap listesi yüklenirken beklenmeyen bir bağlantı hatası oluştu.',
      );
    }
  }
}
