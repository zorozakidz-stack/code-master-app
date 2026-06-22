import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class DnsLookupPage extends StatefulWidget {
  const DnsLookupPage({super.key});

  @override
  State<DnsLookupPage> createState() => _DnsLookupPageState();
}

class _DnsLookupPageState extends State<DnsLookupPage> {
  final TextEditingController _domainController = TextEditingController();
  bool _isSearching = false;
  List<Map<String, String>> _results = [];

  void _lookup() async {
    String domain = _domainController.text.trim();
    if (domain.isEmpty) return;

    setState(() {
      _isSearching = true;
      _results = [];
    });

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSearching = false;
      _results = [
        {'type': 'A', 'value': '142.250.201.78', 'ttl': '300'},
        {'type': 'AAAA', 'value': '2a00:1450:4001:828::200e', 'ttl': '300'},
        {'type': 'MX', 'value': '10 aspmx.l.google.com', 'ttl': '3600'},
        {'type': 'NS', 'value': 'ns1.google.com', 'ttl': '21600'},
        {'type': 'TXT', 'value': '"v=spf1 include:_spf.google.com ~all"', 'ttl': '3600'},
      ];
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'فحص سجلات DNS',
        'hint': 'أدخل اسم النطاق (مثلاً: google.com)',
        'search': 'بدء الفحص',
        'searching': 'جاري جلب السجلات...',
        'type': 'النوع',
        'value': 'القيمة',
      },
      'en': {
        'title': 'DNS Lookup',
        'hint': 'Enter domain name (e.g., google.com)',
        'search': 'Lookup DNS',
        'searching': 'Fetching records...',
        'type': 'Type',
        'value': 'Value',
      },
      'fr': {
        'title': 'Recherche DNS',
        'hint': 'Entrez le nom de domaine (ex: google.com)',
        'search': 'Rechercher DNS',
        'searching': 'Récupération des enregistrements...',
        'type': 'Type',
        'value': 'Valeur',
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
            Padding(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _domainController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24),
                        prefixIcon: const Icon(Remix.global_line, color: AppTheme.accentGold),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isSearching ? null : _lookup,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                      child: _isSearching 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : Text(_t('search')),
                    ),
                  ],
                ),
              ),
            ),
            if (_isSearching)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(_t('searching'), style: const TextStyle(color: Colors.white54)),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final res = _results[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGold.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3)),
                            ),
                            child: Text(res['type']!, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(res['value']!, style: const TextStyle(color: Colors.white, fontFamily: 'monospace')),
                                Text("TTL: ${res['ttl']}", style: const TextStyle(color: Colors.white38, fontSize: 10)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
