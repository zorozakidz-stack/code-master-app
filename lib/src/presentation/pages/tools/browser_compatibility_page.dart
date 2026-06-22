import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class BrowserCompatibilityPage extends StatefulWidget {
  const BrowserCompatibilityPage({super.key});

  @override
  State<BrowserCompatibilityPage> createState() => _BrowserCompatibilityPageState();
}

class _BrowserCompatibilityPageState extends State<BrowserCompatibilityPage> {
  final TextEditingController _controller = TextEditingController();
  bool _showResult = false;

  void _check() {
    if (_controller.text.isNotEmpty) {
      setState(() => _showResult = true);
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'فاحص توافق المتصفحات',
        'hint': 'أدخل خاصية (مثلاً: flexbox, grid, fetch)',
        'check': 'فحص التوافق',
        'browser': 'المتصفح',
        'status': 'الحالة',
        'version': 'الإصدار',
        'supported': 'مدعوم',
        'partial': 'مدعوم جزئياً',
      },
      'en': {
        'title': 'Browser Compatibility Checker',
        'hint': 'Enter feature (e.g., flexbox, grid, fetch)',
        'check': 'Check Compatibility',
        'browser': 'Browser',
        'status': 'Status',
        'version': 'Version',
        'supported': 'Supported',
        'partial': 'Partial Support',
      },
      'fr': {
        'title': 'Compatibilité Navigateur',
        'hint': 'Entrez la fonction (ex: flexbox, grid)',
        'check': 'Vérifier',
        'browser': 'Navigateur',
        'status': 'Statut',
        'version': 'Version',
        'supported': 'Supporté',
        'partial': 'Partiel',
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: _t('hint'),
                          hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                          prefixIcon: const Icon(Remix.chrome_line, color: AppTheme.accentGold),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _check,
                      icon: const Icon(Remix.search_2_line, color: AppTheme.accentGold),
                    ),
                  ],
                ),
              ),
              if (_showResult) ...[
                const SizedBox(height: 48),
                _buildBrowserRow('Chrome', '120+', AppTheme.successGreen, Remix.chrome_fill, _t('supported')),
                _buildBrowserRow('Firefox', '115+', AppTheme.successGreen, Remix.firefox_fill, _t('supported')),
                _buildBrowserRow('Safari', '17+', AppTheme.accentGold, Remix.safari_fill, _t('partial')),
                _buildBrowserRow('Edge', '120+', AppTheme.successGreen, Remix.edge_fill, _t('supported')),
                _buildBrowserRow('Opera', '105+', AppTheme.successGreen, Remix.opera_fill, _t('supported')),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrowserRow(String name, String version, Color color, IconData icon, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("${_t('version')}: $version", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
