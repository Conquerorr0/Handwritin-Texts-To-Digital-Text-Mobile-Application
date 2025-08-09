// Domain katmanı: OCR için soyutlama
import 'dart:io';

abstract class OcrRepository {
  /// Görselden metni çıkarır. Hata durumlarında anlamlı exception fırlatılır.
  Future<String> recognize(File image);
}
