import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class PercentageCalculatorPage extends StatefulWidget {
  const PercentageCalculatorPage({super.key});

  @override
  State<PercentageCalculatorPage> createState() => _PercentageCalculatorPageState();
}

class _PercentageCalculatorPageState extends State<PercentageCalculatorPage> {
  final TextEditingController _val1 = TextEditingController();
  final TextEditingController _val2 = TextEditingController();
  String _result = "";
  int _calcType = 0; // 0: what is X% of Y, 1: X is what % of Y, 2: increase/decrease

  void _calculate() {
    double v1 = double.tryParse(_val1.text) ?? 0;
    double v2 = double.tryParse(_val2.text) ?? 0;
    double res = 0;

    if (_calcType == 0) {
      res = (v1 / 100) * v2;
      setState(() => _result = "$v1% of $v2 is $res");
    } else if (_calcType == 1) {
      if (v2 == 0) return;
      res = (v1 / v2) * 100;
      setState(() => _result = "$v1 is ${res.toStringAsFixed(2)}% of $v2");
    } else {
      if (v1 == 0) return;
      res = ((v2 - v1) / v1) * 100;
      String type = res >= 0 ? "Increase" : "Decrease";
      setState(() => _result = "${res.abs().toStringAsFixed(2)}% $type");
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة النسبة المئوية',
        'type0': 'كم هي X% من Y؟',
        'type1': 'X هي كم % من Y؟',
        'type2': 'الزيادة / النقصان %',
        'calc': 'احسب النتيجة',
        'valX': 'القيمة X',
        'valY': 'القيمة Y',
      },
      'en': {
        'title': 'Percentage Calculator',
        'type0': 'What is X% of Y?',
        'type1': 'X is what % of Y?',
        'type2': 'Increase / Decrease %',
        'calc': 'Calculate',
        'valX': 'Value X',
        'valY': 'Value Y',
      },
      'fr': {
        'title': 'Calculateur de pourcentage',
        'type0': 'Quel est X% de Y ?',
        'type1': 'X est quel % de Y ?',
        'type2': 'Augmentation / Diminution %',
        'calc': 'Calculer',
        'valX': 'Valeur X',
        'valY': 'Valeur Y',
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
              _buildTypeSelector(),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TextField(
                      controller: _val1,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: _t('valX'),
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Remix.hashtag, color: AppTheme.accentGold, size: 18),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _val2,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: _t('valY'),
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Remix.hashtag, color: AppTheme.accentGold, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 40),
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      _result,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.accentGold, fontSize: 24, fontWeight: FontWeight.bold),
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

  Widget _buildTypeSelector() {
    return Column(
      children: [
        _typeButton(0, _t('type0')),
        const SizedBox(height: 12),
        _typeButton(1, _t('type1')),
        const SizedBox(height: 12),
        _typeButton(2, _t('type2')),
      ],
    );
  }

  Widget _typeButton(int index, String label) {
    bool isSelected = _calcType == index;
    return InkWell(
      onTap: () => setState(() {
        _calcType = index;
        _result = "";
      }),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderColor: isSelected ? AppTheme.accentGold : Colors.white10,
        child: Row(
          children: [
            Icon(isSelected ? Remix.checkbox_circle_fill : Remix.checkbox_blank_circle_line, 
                 color: isSelected ? AppTheme.accentGold : Colors.white24),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.white60))),
          ],
        ),
      ),
    );
  }
}
