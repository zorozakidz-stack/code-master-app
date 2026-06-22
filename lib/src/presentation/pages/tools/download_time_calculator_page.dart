import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class DownloadTimeCalculatorPage extends StatefulWidget {
  const DownloadTimeCalculatorPage({super.key});

  @override
  State<DownloadTimeCalculatorPage> createState() => _DownloadTimeCalculatorPageState();
}

class _DownloadTimeCalculatorPageState extends State<DownloadTimeCalculatorPage> {
  final TextEditingController _sizeController = TextEditingController();
  double _speedMbps = 10;
  String _result = "";

  final Map<double, String> _speeds = {
    1: "1 Mbps (Slow)",
    5: "5 Mbps (Basic ADSL)",
    10: "10 Mbps (Standard)",
    50: "50 Mbps (Fiber)",
    100: "100 Mbps (High Speed)",
    1000: "1 Gbps (Giga Fiber)",
  };

  void _calculate() {
    double sizeMb = double.tryParse(_sizeController.text) ?? 0;
    if (sizeMb <= 0) return;

    // Mbps to MB/s: divide by 8
    double speedMBs = _speedMbps / 8;
    double totalSeconds = sizeMb / speedMBs;

    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = (totalSeconds % 60).toInt();

    setState(() {
      _result = "";
      if (hours > 0) _result += "$hours ${_t('h')} ";
      if (minutes > 0) _result += "$minutes ${_t('m')} ";
      _result += "$seconds ${_t('s')}";
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة وقت التحميل',
        'size': 'حجم الملف (بالـ MB)',
        'speed': 'سرعة الإنترنت',
        'calc': 'احسب الوقت المتوقع',
        'result': 'وقت التحميل المتوقع:',
        'h': 'ساعة', 'm': 'دقيقة', 's': 'ثانية',
      },
      'en': {
        'title': 'Download Time Calculator',
        'size': 'File Size (MB)',
        'speed': 'Internet Speed',
        'calc': 'Calculate Time',
        'result': 'Estimated Time:',
        'h': 'h', 'm': 'm', 's': 's',
      },
      'fr': {
        'title': 'Calculateur de téléchargement',
        'size': 'Taille du fichier (Mo)',
        'speed': 'Vitesse Internet',
        'calc': 'Calculer le temps',
        'result': 'Temps estimé :',
        'h': 'h', 'm': 'm', 's': 's',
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
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _sizeController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      onChanged: (val) => _calculate(),
                      decoration: InputDecoration(
                        labelText: _t('size'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        prefixIcon: const Icon(Remix.hard_drive_2_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(_t('speed'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    DropdownButton<double>(
                      value: _speedMbps,
                      isExpanded: true,
                      dropdownColor: AppTheme.surfaceDark,
                      items: _speeds.entries.map((e) {
                        return DropdownMenuItem<double>(
                          value: e.key,
                          child: Text(e.value, style: const TextStyle(color: Colors.white, fontSize: 14)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _speedMbps = val!);
                        _calculate();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              if (_result.isNotEmpty) ...[
                Text(_t('result'), style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 20),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Remix.time_line, color: AppTheme.accentGold, size: 40),
                        const SizedBox(height: 16),
                        Text(
                          _result,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
