// Data katmanı: Google Cloud Vision HTTP servisi
// Dikkat: API anahtarı istemci tarafında tutulduğu için APK/IPA'dan çıkarılabilir.
// Üretimde proxy/backend üzerinden saklanması önerilir.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/utils/image_utils.dart';
import '../domain/ocr_repository.dart';

/// API anahtarı tek noktadan yönetilir.
/// Uyarı: Güvenlik riski — sadece örnek amaçlıdır.
const apiKey = 'AIzaSyBCrraemmCXobAcZYeKQIJQyup5B0B-bGw';

class VisionService implements OcrRepository {
  static const String _endpoint =
      'https://vision.googleapis.com/v1/images:annotate';

  @override
  Future<String> recognize(File image) async {
    final base64Image = await resizeAndEncodeBase64(image);

    final body = {
      'requests': [
        {
          'image': {'content': base64Image},
          'features': [
            {'type': 'DOCUMENT_TEXT_DETECTION'}
          ]
        }
      ]
    };

    final uri = Uri.parse('$_endpoint?key=$apiKey');
    late http.Response response;
    try {
      response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } on SocketException {
      throw Exception('Ağa erişilemedi. Lütfen bağlantınızı kontrol edin.');
    } on HttpException {
      throw Exception('Sunucuya erişilemedi. Daha sonra tekrar deneyin.');
    } on FormatException {
      throw Exception('Geçersiz yanıt alındı.');
    }

    if (response.statusCode != 200) {
      final status = response.statusCode;
      final details = response.body;
      if (status == 400) {
        throw Exception('İstek geçersiz (400). Detay: $details');
      } else if (status == 401 || status == 403) {
        throw Exception('Yetkilendirme hatası (API anahtarı). Detay: $details');
      } else if (status == 413) {
        throw Exception(
            'Görsel çok büyük (413). Lütfen daha küçük bir görsel deneyin.');
      } else if (status == 429) {
        throw Exception(
            'Çok fazla istek (429). Lütfen kısa süre sonra tekrar deneyin.');
      }
      throw Exception('Vision hatası $status: $details');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final responses = data['responses'] as List<dynamic>?;
    if (responses == null || responses.isEmpty) {
      throw Exception('Boş yanıt alındı.');
    }
    final first = responses.first as Map<String, dynamic>;
    final full = (first['fullTextAnnotation'] as Map<String, dynamic>?)?['text']
        as String?;
    if (full != null && full.trim().isNotEmpty) return full;

    final anns = first['textAnnotations'] as List<dynamic>?;
    final desc = (anns != null && anns.isNotEmpty)
        ? (anns.first as Map<String, dynamic>)['description'] as String?
        : null;
    return (desc != null && desc.trim().isNotEmpty) ? desc : '';
  }
}
