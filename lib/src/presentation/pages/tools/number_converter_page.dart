import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class NumberConverterPage extends StatefulWidget {
  const NumberConverterPage({super.key});

  @override
  State<NumberConverterPage> createState() => _NumberConverterPageState();
}

class _NumberConverterPageState extends State<NumberConverterPage> {
  final TextEditingController _inputController = TextEditingController(text: "255");
  String _sourceBase = 'Decimal';
  
  String _bin = "";
  String _oct = "";
  String _dec = "";
  String _hex = "";

  void _convert() {
    String input = _inputController.text.trim();
    if (input.isEmpty) return;

    try {
      int value;
      switch (_sourceBase) {
        case 'Binary': value = int.parse(input, radix: 2); break;
        case 'Octal': value = int.parse(input, radix: 8); break;
        case 'Hexadecimal': value = int.parse(input, radix: 16); break;
        default: value = int.parse(input, radix: 10);
      }

      setState(() {
        _bin = value.toRadixString(2).toUpperCase();
        _oct = value.toRadixString(8).toUpperCase();
        _dec = value.toRadixString(10).toUpperCase();
        _hex = value.toRadixString(16).toUpperCase();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid input for selected base")));
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول الأنظمة العددية',
        'input': 'أدخل الرقم',
        'source': 'النظام المصدر',
        'convert': 'تحويل الآن',
        'bin': 'ثنائي (Binary)',
        'oct': 'ثماني (Octal)',
        'dec': 'عشري (Decimal)',
        'hex': 'ست عشري (Hex)',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'Number System Converter',
        'input': 'Enter Number',
        'source': 'Source Base',
        'convert': 'Convert Now',
        'bin': 'Binary',
        'oct': 'Octal',
        'dec': 'Decimal',
        'hex': 'Hexadecimal',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Convertisseur de base',
        'input': 'Entrez le nombre',
        'source': 'Base source',
        'convert': 'Convertir',
        'bin': 'Binaire',
        'oct': 'Octal',
        'dec': 'Décimal',
        'hex': 'Hexadécimal',
        'copy': 'Copié !',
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
                      controller: _inputController,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        labelText: _t('input'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        prefixIcon: const Icon(Remix.computer_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('source'), style: const TextStyle(color: Colors.white54)),
                        DropdownButton<String>(
                          value: _sourceBase,
                          dropdownColor: AppTheme.surfaceDark,
                          items: ['Decimal', 'Binary', 'Octal', 'Hexadecimal'].map((b) {
                            return DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(color: AppTheme.accentGold)));
                          }).toList(),
                          onChanged: (v) => setState(() => _sourceBase = v!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _convert,
                child: Text(_t('convert')),
              ),
              if (_dec.isNotEmpty) ...[
                const SizedBox(height: 48),
                _buildResultCard(_t('dec'), _dec),
                const SizedBox(height: 12),
                _buildResultCard(_t('bin'), _bin),
                const SizedBox(height: 12),
                _buildResultCard(_t('oct'), _oct),
                const SizedBox(height: 12),
                _buildResultCard(_t('hex'), _hex),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(String label, String value) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Remix.file_copy_line, color: Colors.white24, size: 18),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
            },
          ),
        ],
      ),
    );
  }
}
