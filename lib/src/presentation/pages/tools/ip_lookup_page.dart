import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class IpLookupPage extends StatefulWidget {
  const IpLookupPage({super.key});

  @override
  State<IpLookupPage> createState() => _IpLookupPageState();
}

class _IpLookupPageState extends State<IpLookupPage> {
  final TextEditingController _ipController = TextEditingController();
  bool _isSearching = false;
  Map<String, String>? _result;

  void _lookup() async {
    String ip = _ipController.text.trim();
    if (ip.isEmpty) return;

    setState(() {
      _isSearching = true;
      _result = null;
    });

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSearching = false;
      _result = {
        'isp': 'Google LLC',
        'location': 'Mountain View, California, US',
        'coords': '37.422, -122.084',
        'timezone': 'America/Los_Angeles',
        'type': 'IPv4',
      };
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'فحص عنوان IP',
        'hint': 'أدخل عنوان IP (مثلاً: 8.8.8.8)',
        'lookup': 'بدء الفحص',
        'searching': 'جاري جلب بيانات العنوان...',
        'isp': 'مزود الخدمة',
        'location': 'الموقع',
        'coords': 'الإحداثيات',
        'timezone': 'التوقيت',
      },
      'en': {
        'title': 'IP Lookup',
        'hint': 'Enter IP address (e.g., 8.8.8.8)',
        'lookup': 'Lookup IP',
        'searching': 'Fetching IP info...',
        'isp': 'ISP Provider',
        'location': 'Location',
        'coords': 'Coordinates',
        'timezone': 'Timezone',
      },
      'fr': {
        'title': 'Recherche d\'IP',
        'hint': 'Entrez l\'adresse IP (ex: 8.8.8.8)',
        'lookup': 'Rechercher IP',
        'searching': 'Récupération des infos...',
        'isp': 'Fournisseur ISP',
        'location': 'Emplacement',
        'coords': 'Coordonnées',
        'timezone': 'Fuseau horaire',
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _ipController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24),
                        prefixIcon: const Icon(Remix.compass_discover_line, color: AppTheme.accentGold),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isSearching ? null : _lookup,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                      child: _isSearching 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : Text(_t('lookup')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              if (_result != null) ...[
                _buildInfoRow(Remix.server_line, _t('isp'), _result!['isp']!),
                _buildInfoRow(Remix.map_pin_line, _t('location'), _result!['location']!),
                _buildInfoRow(Remix.focus_2_line, _t('coords'), _result!['coords']!),
                _buildInfoRow(Remix.time_line, _t('timezone'), _result!['timezone']!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.accentGold, size: 24),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
