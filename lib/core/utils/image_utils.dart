// Görsel ön işleme yardımcıları
// - Büyük görselleri uzun kenarı maxDim olacak şekilde küçültür
// - JPEG kalite ayarıyla encode eder ve Base64 string döner
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

Future<String> resizeAndEncodeBase64(
  File file, {
  int maxDim = 1600,
  int quality = 85,
}) async {
  final bytes = await file.readAsBytes();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    // decode edilemediyse orijinalini base64 dön
    return base64Encode(bytes);
  }

  img.Image processed = decoded;
  final isTooLarge = decoded.width > maxDim || decoded.height > maxDim;
  if (isTooLarge) {
    processed = img.copyResize(
      decoded,
      width: decoded.width >= decoded.height ? maxDim : null,
      height: decoded.height > decoded.width ? maxDim : null,
      interpolation: img.Interpolation.average,
    );
  }

  final jpg = img.encodeJpg(processed, quality: quality);
  return base64Encode(jpg);
}
