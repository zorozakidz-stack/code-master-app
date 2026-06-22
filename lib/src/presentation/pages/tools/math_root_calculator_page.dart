import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class MathRootCalculatorPage extends StatefulWidget {
  const MathRootCalculatorPage({super.key});

  @override
  State<MathRootCalculatorPage> createState() => _MathRootCalculatorPageState();
}

class _MathRootCalculatorPageState extends State<MathRootCalculatorPage> {
  final TextEditingController _numController = TextEditingController(text: "16");
  final TextEditingController _nController = TextEditingController(text: "2");
  String _result = "";

  void _calculate(int type) {
    double num = double.tryParse(_numController.text) ?? 0;
    double res = 0;
    
    if (type == 2) {
      res = math.sqrt(num);
    } else if (type == 3) {
      res = math.pow(num, 1/3).toDouble();
    } else {
      double n = double.tryParse(_nController.text) ?? 2;
      res = math.pow(num, 1/n).toDouble();
    }

    setState(() {
      _result = res.toStringAsFixed(type == 2 && res % 1 == 0 ? 0 : 4);
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة الجذور الرياضية',
        'number': 'الرقم',
        'n': 'قيمة n (للجذر n)',
        'result': 'النتيجة:',
        'sqrt': 'جذر تربيعي (√)',
        'cbrt': 'جذر تكعيبي (³√)',
        'nrt': 'جذر من الدرجة n',
      },
      'en': {
        'title': 'Math Root Calculator',
        'number': 'Number',
        'n': 'Value of n (for n-th root)',
        'result': 'Result:',
        'sqrt': 'Square Root (√)',
        'cbrt': 'Cube Root (³√)',
        'nrt': 'n-th Root',
      },
      'fr': {
        'title': 'Calculateur de racines',
        'number': 'Nombre',
        'n': 'Valeur de n (racine n-ième)',
        'result': 'Résultat :',
        'sqrt': 'Racine carrée (√)',
        'cbrt': 'Racine cubique (³√)',
        'nrt': 'Racine n-ième',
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
                      controller: _numController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        labelText: _t('number'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _nController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white70, fontSize: 18),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        labelText: _t('n'),
                        labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: _buildActionButton(_t('sqrt'), () => _calculate(2))),
                  const SizedBox(width: 12),
                  Expanded(child: _buildActionButton(_t('cbrt'), () => _calculate(3))),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: _buildActionButton(_t('nrt'), () => _calculate(0), isPrimary: true),
              ),
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 60),
                Text(_t('result'), style: const TextStyle(color: Colors.white54)),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  borderColor: AppTheme.accentGold,
                  child: Center(
                    child: Text(
                      _result,
                      style: const TextStyle(color: AppTheme.accentGold, fontSize: 48, fontWeight: FontWeight.bold),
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

  Widget _buildActionButton(String label, VoidCallback onPressed, {bool isPrimary = false}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.1),
        foregroundColor: isPrimary ? Colors.black : Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
