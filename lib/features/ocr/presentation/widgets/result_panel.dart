// Sonuç paneli: metni gösterir ve kopyalama aksiyonu sunar
import 'package:flutter/material.dart';

class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.text,
    required this.loading,
    required this.error,
    required this.onCopy,
    required this.onShare,
    required this.onSave,
  });

  final String text;
  final bool loading;
  final String? error;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasResult =
        text.trim().isNotEmpty && text.trim() != '(Metin algılanamadı)';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (loading) const LinearProgressIndicator(minHeight: 2),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error!,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Scrollbar(
              child: SingleChildScrollView(
                child: SelectableText(
                  hasResult ? text : 'Sonuç burada görünecek...',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: hasResult ? onCopy : null,
              icon: const Icon(Icons.copy),
              label: const Text('Kopyala'),
            ),
            OutlinedButton.icon(
              onPressed: hasResult ? onShare : null,
              icon: const Icon(Icons.ios_share),
              label: const Text('Paylaş'),
            ),
            ElevatedButton.icon(
              onPressed: hasResult
                  ? () async {
                      await onSave();
                    }
                  : null,
              icon: const Icon(Icons.note_add_outlined),
              label: const Text('Notlara Kaydet'),
            ),
          ],
        ),
      ],
    );
  }
}
