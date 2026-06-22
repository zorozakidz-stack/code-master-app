import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:math';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class PasswordGeneratorPage extends StatefulWidget {
  const PasswordGeneratorPage({super.key});

  @override
  State<PasswordGeneratorPage> createState() => _PasswordGeneratorPageState();
}

class _PasswordGeneratorPageState extends State<PasswordGeneratorPage> {
  double _length = 16;
  bool _useUppercase = true;
  bool _useLowercase = true;
  bool _useNumbers = true;
  bool _useSymbols = true;
  String _generatedPassword = "";

  void _generatePassword() {
    const String uppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    const String lowercase = "abcdefghijklmnopqrstuvwxyz";
    const String numbers = "0123456789";
    const String symbols = "!@#\$%^&*()_+{}[]|:;<>,.?/~";

    String charPool = "";
    if (_useUppercase) charPool += uppercase;
    if (_useLowercase) charPool += lowercase;
    if (_useNumbers) charPool += numbers;
    if (_useSymbols) charPool += symbols;

    if (charPool.isEmpty) {
      setState(() => _generatedPassword = "");
      return;
    }

    Random rand = Random();
    String password = "";
    for (int i = 0; i < _length.toInt(); i++) {
      password += charPool[rand.nextInt(charPool.length)];
    }

    setState(() {
      _generatedPassword = password;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد كلمات المرور',
        'length': 'طول كلمة المرور',
        'uppercase': 'أحرف كبيرة (ABC)',
        'lowercase': 'أحرف صغيرة (abc)',
        'numbers': 'أرقام (123)',
        'symbols': 'رموز (!@#)',
        'generate': 'توليد كلمة مرور',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'Password Generator',
        'length': 'Password Length',
        'uppercase': 'Uppercase (ABC)',
        'lowercase': 'Lowercase (abc)',
        'numbers': 'Numbers (123)',
        'symbols': 'Symbols (!@#)',
        'generate': 'Generate Password',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Générateur de mots de passe',
        'length': 'Longueur du mot de passe',
        'uppercase': 'Majuscules (ABC)',
        'lowercase': 'Minuscules (abc)',
        'numbers': 'Chiffres (123)',
        'symbols': 'Symboles (!@#)',
        'generate': 'Générer le mot de passe',
        'copy': 'Copié !',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    _generatePassword();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('title')),
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_s_line),
          onPressed: () => Navigator.pop(context),
        ),
      ),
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
                      readOnly: true,
                      controller: TextEditingController(text: _generatedPassword),
                      style: const TextStyle(color: AppTheme.accentGold, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          icon: const Icon(Remix.file_copy_line, color: AppTheme.accentGold),
                          onPressed: () {
                            if (_generatedPassword.isNotEmpty) {
                              Clipboard.setData(ClipboardData(text: _generatedPassword));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(_t('copy')), backgroundColor: AppTheme.successGreen),
                              );
                            }
                          },
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('length'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text("${_length.toInt()}", style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: _length,
                      min: 6,
                      max: 32,
                      activeColor: AppTheme.accentGold,
                      inactiveColor: Colors.white10,
                      onChanged: (val) => setState(() => _length = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildOption(_t('uppercase'), _useUppercase, (val) => setState(() => _useUppercase = val)),
              _buildOption(_t('lowercase'), _useLowercase, (val) => setState(() => _useLowercase = val)),
              _buildOption(_t('numbers'), _useNumbers, (val) => setState(() => _useNumbers = val)),
              _buildOption(_t('symbols'), _useSymbols, (val) => setState(() => _useSymbols = val)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _generatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Remix.refresh_line),
                    const SizedBox(width: 12),
                    Text(_t('generate'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(String label, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppTheme.accentGold,
              activeTrackColor: AppTheme.accentGold.withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }
}
