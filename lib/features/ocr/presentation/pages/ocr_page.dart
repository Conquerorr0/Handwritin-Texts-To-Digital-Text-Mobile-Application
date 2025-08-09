// OCR sayfası: görsel seçimi, OCR tetikleme ve sonuç görüntüleme
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/ui/snack.dart';
import '../../application/ocr_controller.dart';
import '../widgets/result_panel.dart';

class OcrPage extends StatefulWidget {
  const OcrPage({super.key, required this.controller});

  final OcrController controller;

  @override
  State<OcrPage> createState() => _OcrPageState();
}

class _OcrPageState extends State<OcrPage> {
  OcrController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    c.addListener(_onChanged);
  }

  @override
  void dispose() {
    c.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('El Yazısı → Metin (Vision OCR)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Görsel seçin/çekin ve “Metni Çıkar”a basın. Sonucu kopyalayın, paylaşın ya da .txt olarak kaydedin.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => c.pick(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => c.pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ImagePreview(file: c.image),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: (c.image != null && !c.loading) ? c.runOcr : null,
              icon: const Icon(Icons.text_snippet_outlined),
              label: const Text('Metni Çıkar'),
            ),
            const SizedBox(height: 12),
            Text('Kalan istek: ${c.remainingQuota}',
                style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Expanded(
              child: ResultPanel(
                text: c.result,
                loading: c.loading,
                error: c.error,
                onCopy: () async {
                  await c.copyResult();
                  if (!mounted) return;
                  showSnack(context, 'Metin panoya kopyalandı');
                },
                onShare: () async {
                  await c.shareResult();
                },
                onSave: () async {
                  final path = await c.saveResultAsTxt();
                  if (!mounted) return;
                  if (path != null) {
                    showSnack(
                      context,
                      'Metin .txt olarak kaydedildi',
                      actionLabel: 'Notlara Gönder',
                      onAction: () async => c.shareResult(),
                    );
                  } else {
                    showSnack(context, 'Kaydetme başarısız');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.file});
  final File? file;

  @override
  Widget build(BuildContext context) {
    if (file == null) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(child: Text('Görsel seçilmedi')),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.file(file!, fit: BoxFit.cover),
      ),
    );
  }
}
