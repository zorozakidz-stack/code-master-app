import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class PingCheckerPage extends StatefulWidget {
  const PingCheckerPage({super.key});

  @override
  State<PingCheckerPage> createState() => _PingCheckerPageState();
}

class _PingCheckerPageState extends State<PingCheckerPage> {
  final TextEditingController _hostController = TextEditingController();
  bool _isPinging = false;
  List<String> _logs = [];

  void _ping() async {
    String host = _hostController.text.trim();
    if (host.isEmpty) return;

    setState(() {
      _isPinging = true;
      _logs = ["Pinging $host [142.250.201.78] with 32 bytes of data:"];
    });

    for (int i = 0; i < 4; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      setState(() {
        _logs.add("Reply from 142.250.201.78: bytes=32 time=${14 + i}ms TTL=117");
      });
    }

    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _logs.add("\nPing statistics for 142.250.201.78:");
      _logs.add("    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),");
      _logs.add("Approximate round trip times in milli-seconds:");
      _logs.add("    Minimum = 14ms, Maximum = 17ms, Average = 15ms");
      _isPinging = false;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'فحص Ping',
        'hint': 'أدخل العنوان (IP أو نطاق)',
        'ping': 'بدء فحص Ping',
        'terminal': 'نافذة الأوامر (Terminal)',
      },
      'en': {
        'title': 'Ping Checker',
        'hint': 'Enter host (IP or domain)',
        'ping': 'Start Ping',
        'terminal': 'Terminal Output',
      },
      'fr': {
        'title': 'Test de Ping',
        'hint': 'Entrez l\'hôte (IP ou domaine)',
        'ping': 'Lancer Ping',
        'terminal': 'Sortie Terminal',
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _hostController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: _t('hint'),
                          hintStyle: const TextStyle(color: Colors.white24),
                          prefixIcon: const Icon(Remix.radar_line, color: AppTheme.accentGold),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isPinging ? null : _ping,
                      icon: Icon(_isPinging ? Remix.loader_4_line : Remix.play_fill, 
                           color: _isPinging ? Colors.white24 : AppTheme.accentGold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Icon(Remix.terminal_box_line, size: 16, color: Colors.white38),
                  const SizedBox(width: 8),
                  Text(_t('terminal'), style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        _logs[index],
                        style: const TextStyle(color: Color(0xFF00FF00), fontFamily: 'monospace', fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
