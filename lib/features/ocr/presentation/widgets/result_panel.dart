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
            clipBehavior: Clip.antiAlias,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sonuç',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: theme.colorScheme.primary)),
                    IconButton(
                      tooltip: 'Kopyala',
                      icon: const Icon(Icons.copy),
                      onPressed: hasResult ? onCopy : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Scrollbar(
                    child: SingleChildScrollView(
                      child: SelectableText(
                        hasResult ? text : 'Sonuç burada görünecek...',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer),
                      ),
                    ),
                  ),
                ),
              ],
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
