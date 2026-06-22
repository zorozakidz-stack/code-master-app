import 'package:flutter/material.dart';
import '../../../config/theme.dart';


class MarkdownEditorPage extends StatefulWidget {
  const MarkdownEditorPage({super.key});

  @override
  State<MarkdownEditorPage> createState() => _MarkdownEditorPageState();
}

class _MarkdownEditorPageState extends State<MarkdownEditorPage> {
  final TextEditingController _controller = TextEditingController(text: "# Hello Markdown\n\n**Bold Text** and *Italic Text*.\n\n- Item 1\n- Item 2");
  
  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محرر Markdown المباشر',
        'editor': 'المحرر (Editor)',
        'preview': 'المعاينة (Preview)',
        'placeholder': 'اكتب بأسلوب Markdown هنا...',
      },
      'en': {
        'title': 'Live Markdown Editor',
        'editor': 'Editor',
        'preview': 'Preview',
        'placeholder': 'Write Markdown here...',
      },
      'fr': {
        'title': 'Éditeur Markdown',
        'editor': 'Éditeur',
        'preview': 'Aperçu',
        'placeholder': 'Écrivez ici...',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_t('title'))),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_t('editor'), style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: TextField(
                          controller: _controller,
                          maxLines: null,
                          style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                          decoration: InputDecoration(
                            hintText: _t('placeholder'),
                            hintStyle: const TextStyle(color: Colors.white24),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                          onChanged: (val) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: Colors.white10, height: 1),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_t('preview'), style: const TextStyle(color: AppTheme.accentGold, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SingleChildScrollView(
                          child: _buildRichPreview(_controller.text),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRichPreview(String text) {
    List<Widget> widgets = [];
    final lines = text.split('\n');

    for (var line in lines) {
      if (line.startsWith('# ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(line.substring(2), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ));
      } else if (line.startsWith('- ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("• ", style: TextStyle(color: AppTheme.accentGold, fontSize: 18)),
              Expanded(child: Text(line.substring(2), style: const TextStyle(color: Colors.white70, fontSize: 14))),
            ],
          ),
        ));
      } else if (line.isEmpty) {
        widgets.add(const SizedBox(height: 12));
      } else {
        // Basic bold handling
        String processed = line.replaceAll('**', '').replaceAll('*', '');
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(processed, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets.isEmpty ? [const Text("...")] : widgets,
    );
  }
}
