// Application katmanı: Basit ViewModel/Controller
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_saver/file_saver.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/ocr_repository.dart';

class OcrController extends ChangeNotifier {
  OcrController(this.repository);

  final OcrRepository repository;

  File? image;
  String result = '';
  String? error;
  bool loading = false;
  int remainingQuota = 1000;

  static const String _quotaKey = 'ocr_remaining_quota';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    remainingQuota = prefs.getInt(_quotaKey) ?? 1000;
    notifyListeners();
  }

  Future<void> pick(ImageSource source) async {
    error = null;
    result = '';
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      image = File(picked.path);
    }
    notifyListeners();
  }

  Future<void> runOcr() async {
    if (image == null) return;
    if (remainingQuota <= 0) {
      error = 'Günlük limit bitti. Daha sonra tekrar deneyin.';
      notifyListeners();
      return;
    }
    loading = true;
    error = null;
    result = '';
    notifyListeners();
    try {
      final text = await repository.recognize(image!);
      result = text.trim().isEmpty ? '(Metin algılanamadı)' : text;
      await _decrementQuota();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _decrementQuota() async {
    remainingQuota = (remainingQuota > 0) ? remainingQuota - 1 : 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_quotaKey, remainingQuota);
  }

  void clear() {
    image = null;
    result = '';
    error = null;
    notifyListeners();
  }

  bool get hasResult =>
      result.trim().isNotEmpty && result.trim() != '(Metin algılanamadı)';

  Future<void> copyResult() async {
    if (!hasResult) return;
    await Clipboard.setData(ClipboardData(text: result));
  }

  Future<void> shareResult() async {
    if (!hasResult) return;
    await Share.share(result, subject: 'OCR Sonucu');
  }

  Future<String?> saveResultAsTxt() async {
    if (!hasResult) return null;
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final name = 'ocr_$timestamp.txt';
    final bytes = Uint8List.fromList(result.codeUnits);
    final path = await FileSaver.instance.saveFile(
      name: name,
      bytes: bytes,
      ext: 'txt',
      mimeType: MimeType.text,
    );
    return path;
  }
}
