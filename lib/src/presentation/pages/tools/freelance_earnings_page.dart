import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class FreelanceEarningsPage extends StatefulWidget {
  const FreelanceEarningsPage({super.key});

  @override
  State<FreelanceEarningsPage> createState() => _FreelanceEarningsPageState();
}

class _FreelanceEarningsPageState extends State<FreelanceEarningsPage> {
  final TextEditingController _rateController = TextEditingController(text: "30");
  final TextEditingController _hoursController = TextEditingController(text: "40");
  final TextEditingController _weeksController = TextEditingController(text: "4");
  final TextEditingController _taxController = TextEditingController(text: "20");

  double _monthlyNet = 0;
  double _yearlyNet = 0;
  double _totalTax = 0;

  void _calculate() {
    double rate = double.tryParse(_rateController.text) ?? 0;
    double hours = double.tryParse(_hoursController.text) ?? 0;
    double weeks = double.tryParse(_weeksController.text) ?? 0;
    double taxPercent = double.tryParse(_taxController.text) ?? 0;

    double grossMonthly = rate * hours * weeks;
    double taxAmount = grossMonthly * (taxPercent / 100);
    
    setState(() {
      _monthlyNet = grossMonthly - taxAmount;
      _yearlyNet = _monthlyNet * 12;
      _totalTax = taxAmount;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة أرباح العمل الحر',
        'rate': 'سعر الساعة',
        'hours': 'الساعات أسبوعياً',
        'weeks': 'الأسابيع شهرياً',
        'tax': 'نسبة الضرائب/المصاريف (%)',
        'calc': 'حساب الأرباح',
        'monthly': 'الدخل الشهري الصافي',
        'yearly': 'الدخل السنوي الصافي',
        'exp': 'إجمالي المصاريف/الضرائب',
      },
      'en': {
        'title': 'Freelance Earnings Calculator',
        'rate': 'Hourly Rate',
        'hours': 'Hours per Week',
        'weeks': 'Weeks per Month',
        'tax': 'Expenses/Tax (%)',
        'calc': 'Calculate Earnings',
        'monthly': 'Monthly Net Income',
        'yearly': 'Yearly Net Income',
        'exp': 'Total Expenses/Tax',
      },
      'fr': {
        'title': 'Calculateur Freelance',
        'rate': 'Taux horaire',
        'hours': 'Heures par semaine',
        'weeks': 'Semaines par mois',
        'tax': 'Dépenses/Taxes (%)',
        'calc': 'Calculer les revenus',
        'monthly': 'Revenu mensuel net',
        'yearly': 'Revenu annuel net',
        'exp': 'Total dépenses/taxes',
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
                    _buildTextField(_rateController, _t('rate'), Remix.money_dollar_box_line),
                    const SizedBox(height: 16),
                    _buildTextField(_hoursController, _t('hours'), Remix.time_line),
                    const SizedBox(height: 16),
                    _buildTextField(_weeksController, _t('weeks'), Remix.calendar_event_line),
                    const SizedBox(height: 16),
                    _buildTextField(_taxController, _t('tax'), Remix.percent_line),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_monthlyNet > 0) ...[
                const SizedBox(height: 48),
                _buildResultCard(_t('monthly'), _monthlyNet.toStringAsFixed(2), isPrimary: true),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildSmallResultCard(_t('yearly'), _yearlyNet.toStringAsFixed(0))),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSmallResultCard(_t('exp'), _totalTax.toStringAsFixed(0))),
                  ],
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

  Widget _buildResultCard(String label, String value, {bool isPrimary = false}) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      borderColor: isPrimary ? AppTheme.accentGold : Colors.white10,
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(color: isPrimary ? AppTheme.accentGold : Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSmallResultCard(String label, String value) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
