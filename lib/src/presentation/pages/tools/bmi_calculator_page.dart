import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class BMICalculatorPage extends StatefulWidget {
  const BMICalculatorPage({super.key});

  @override
  State<BMICalculatorPage> createState() => _BMICalculatorPageState();
}

class _BMICalculatorPageState extends State<BMICalculatorPage> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  double _bmi = 0;
  String _status = "";
  Color _statusColor = Colors.grey;

  void _calculate() {
    double weight = double.tryParse(_weightController.text) ?? 0;
    double height = double.tryParse(_heightController.text) ?? 0;

    if (weight > 0 && height > 0) {
      double heightInMeters = height / 100;
      setState(() {
        _bmi = weight / (heightInMeters * heightInMeters);
        _updateStatus();
      });
    }
  }

  void _updateStatus() {
    if (_bmi < 18.5) {
      _status = _t('underweight');
      _statusColor = Colors.blue;
    } else if (_bmi < 25) {
      _status = _t('normal');
      _statusColor = AppTheme.successGreen;
    } else if (_bmi < 30) {
      _status = _t('overweight');
      _statusColor = AppTheme.warningOrange;
    } else {
      _status = _t('obese');
      _statusColor = AppTheme.errorRed;
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة مؤشر كتلة الجسم (BMI)',
        'weight': 'الوزن (كجم)',
        'height': 'الطول (سم)',
        'calc': 'احسب مؤشر كتلة الجسم',
        'result': 'مؤشر كتلة جسمك هو:',
        'underweight': 'نقص في الوزن',
        'normal': 'وزن مثالي',
        'overweight': 'زيادة في الوزن',
        'obese': 'سمنة مفرطة',
      },
      'en': {
        'title': 'BMI Calculator',
        'weight': 'Weight (kg)',
        'height': 'Height (cm)',
        'calc': 'Calculate BMI',
        'result': 'Your BMI is:',
        'underweight': 'Underweight',
        'normal': 'Normal Weight',
        'overweight': 'Overweight',
        'obese': 'Obese',
      },
      'fr': {
        'title': 'Calculateur d\'IMC',
        'weight': 'Poids (kg)',
        'height': 'Taille (cm)',
        'calc': 'Calculer l\'IMC',
        'result': 'Votre IMC est :',
        'underweight': 'Insuffisance pondérale',
        'normal': 'Poids normal',
        'overweight': 'Surpoids',
        'obese': 'Obésité',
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
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: _t('weight'),
                        prefixIcon: const Icon(Remix.scales_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: _t('height'),
                        prefixIcon: const Icon(Remix.ruler_line, color: AppTheme.accentGold),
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
              if (_bmi > 0) ...[
                const SizedBox(height: 40),
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Text(_t('result'), style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text(_bmi.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Text(_status, style: TextStyle(color: _statusColor, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: (_bmi / 40).clamp(0, 1),
                          minHeight: 12,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
                        ),
                      ),
                    ],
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
