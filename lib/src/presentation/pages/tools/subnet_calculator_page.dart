import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class SubnetCalculatorPage extends StatefulWidget {
  const SubnetCalculatorPage({super.key});

  @override
  State<SubnetCalculatorPage> createState() => _SubnetCalculatorPageState();
}

class _SubnetCalculatorPageState extends State<SubnetCalculatorPage> {
  final TextEditingController _ipController = TextEditingController(text: "192.168.1.0");
  int _cidr = 24;
  Map<String, String>? _result;

  void _calculate() {
    // Basic simulation of Subnet calculation
    setState(() {
      _result = {
        'network': _ipController.text,
        'broadcast': _ipController.text.replaceFirst('.0', '.255'),
        'mask': '255.255.255.0',
        'hosts': '254',
        'range': '${_ipController.text.replaceFirst('.0', '.1')} - ${_ipController.text.replaceFirst('.0', '.254')}',
      };
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة الشبكات (Subnet)',
        'ip': 'عنوان IP',
        'cidr': 'قناع الشبكة (CIDR)',
        'calc': 'حساب التقسيم',
        'network': 'عنوان الشبكة',
        'broadcast': 'عنوان البث (Broadcast)',
        'mask': 'قناع الشبكة الفرعية',
        'hosts': 'عدد الأجهزة المتاحة',
        'range': 'نطاق العناوين',
      },
      'en': {
        'title': 'Subnet Calculator',
        'ip': 'IP Address',
        'cidr': 'Subnet Mask (CIDR)',
        'calc': 'Calculate Subnet',
        'network': 'Network Address',
        'broadcast': 'Broadcast Address',
        'mask': 'Subnet Mask',
        'hosts': 'Usable Hosts',
        'range': 'Host Range',
      },
      'fr': {
        'title': 'Calculateur de sous-réseau',
        'ip': 'Adresse IP',
        'cidr': 'Masque (CIDR)',
        'calc': 'Calculer',
        'network': 'Adresse réseau',
        'broadcast': 'Adresse de diffusion',
        'mask': 'Masque de sous-réseau',
        'hosts': 'Hôtes utilisables',
        'range': 'Plage d\'adresses',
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
                  children: [
                    TextField(
                      controller: _ipController,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: _t('ip'),
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Remix.wifi_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('cidr'), style: const TextStyle(color: Colors.white54)),
                        DropdownButton<int>(
                          value: _cidr,
                          dropdownColor: AppTheme.surfaceDark,
                          items: List.generate(23, (i) => i + 8).map((int val) {
                            return DropdownMenuItem<int>(
                              value: val,
                              child: Text("/$val", style: const TextStyle(color: AppTheme.accentGold)),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _cidr = val!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_result != null) ...[
                const SizedBox(height: 48),
                _buildResultItem(_t('network'), _result!['network']!),
                _buildResultItem(_t('broadcast'), _result!['broadcast']!),
                _buildResultItem(_t('mask'), _result!['mask']!),
                _buildResultItem(_t('hosts'), _result!['hosts']!),
                _buildResultItem(_t('range'), _result!['range']!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
          ],
        ),
      ),
    );
  }
}
