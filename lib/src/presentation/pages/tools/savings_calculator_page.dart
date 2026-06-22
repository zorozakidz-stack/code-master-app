import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class SavingsCalculatorPage extends StatefulWidget {
  const SavingsCalculatorPage({super.key});

  @override
  State<SavingsCalculatorPage> createState() => _SavingsCalculatorPageState();
}

class _SavingsCalculatorPageState extends State<SavingsCalculatorPage> {
  final TextEditingController _targetController = TextEditingController(text: "50000");
  final TextEditingController _initialController = TextEditingController(text: "1000");
  final TextEditingController _monthlyController = TextEditingController(text: "500");
  final TextEditingController _rateController = TextEditingController(text: "4");
  
  String _result = "";

  void _calculate() {
    double target = double.tryParse(_targetController.text) ?? 0;
    double initial = double.tryParse(_initialController.text) ?? 0;
    double monthly = double.tryParse(_monthlyController.text) ?? 0;
    double r = (double.tryParse(_rateController.text) ?? 0) / 100 / 12;

    if (target > initial && monthly > 0) {
      int months = 0;
      double current = initial;
      
      while (current < target && months < 1200) { // Max 100 years
        months++;
        current = current * (1 + r) + monthly;
      }

      setState(() {
        int years = months ~/ 12;
        int remainingMonths = months % 12;
        _result = _t('needed').replaceFirst('{y}', years.toString()).replaceFirst('{m}', remainingMonths.toString());
      });
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة التوفير والاستثمار',
        'target': 'المبلغ المستهدف',
        'initial': 'المبلغ الابتدائي',
        'monthly': 'التوفير الشهري',
        'rate': 'العائد السنوي المتوقع (%)',
        'calc': 'احسب المدة المطلوبة',
        'needed': 'ستحتاج إلى {y} سنة و {m} شهر للوصول لهدفك',
      },
      'en': {
        'title': 'Savings Calculator',
        'target': 'Target Amount',
        'initial': 'Initial Amount',
        'monthly': 'Monthly Savings',
        'rate': 'Expected Annual Return (%)',
        'calc': 'Calculate Time Needed',
        'needed': 'You will need {y} years and {m} months to reach your goal',
      },
      'fr': {
        'title': 'Calculateur d\'épargne',
        'target': 'Objectif d\'épargne',
        'initial': 'Montant initial',
        'monthly': 'Épargne mensuelle',
        'rate': 'Rendement annuel (%)',
        'calc': 'Calculer la durée',
        'needed': 'Il vous faudra {y} ans et {m} mois pour atteindre votre objectif',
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
                    _buildTextField(_targetController, _t('target'), Remix.flag_line),
                    const SizedBox(height: 16),
                    _buildTextField(_initialController, _t('initial'), Remix.wallet_3_line),
                    const SizedBox(height: 16),
                    _buildTextField(_monthlyController, _t('monthly'), Remix.hand_coin_line),
                    const SizedBox(height: 16),
                    _buildTextField(_rateController, _t('rate'), Remix.line_chart_line),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 48),
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  borderColor: AppTheme.accentGold,
                  child: Column(
                    children: [
                      const Icon(Remix.bank_line, color: AppTheme.accentGold, size: 48),
                      const SizedBox(height: 24),
                      Text(
                        _result,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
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

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
        prefixIcon: Icon(icon, color: AppTheme.accentGold, size: 20),
      ),
    );
  }
}
