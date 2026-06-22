import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:math' as math;
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class LoanCalculatorPage extends StatefulWidget {
  const LoanCalculatorPage({super.key});

  @override
  State<LoanCalculatorPage> createState() => _LoanCalculatorPageState();
}

class _LoanCalculatorPageState extends State<LoanCalculatorPage> {
  final TextEditingController _amountController = TextEditingController(text: "10000");
  final TextEditingController _rateController = TextEditingController(text: "5");
  final TextEditingController _periodController = TextEditingController(text: "5");
  
  double _monthlyPayment = 0;
  double _totalPayment = 0;
  double _totalInterest = 0;

  void _calculate() {
    double p = double.tryParse(_amountController.text) ?? 0;
    double r = (double.tryParse(_rateController.text) ?? 0) / 100 / 12;
    int n = (int.tryParse(_periodController.text) ?? 0) * 12;

    if (p > 0 && r > 0 && n > 0) {
      setState(() {
        _monthlyPayment = (p * r * math.pow(1 + r, n)) / (math.pow(1 + r, n) - 1);
        _totalPayment = _monthlyPayment * n;
        _totalInterest = _totalPayment - p;
      });
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة القروض والفائدة',
        'amount': 'مبلغ القرض',
        'rate': 'نسبة الفائدة السنوية (%)',
        'period': 'المدة (بالسنوات)',
        'calc': 'احسب الأقساط',
        'monthly': 'الدفعة الشهرية',
        'total': 'إجمالي المبلغ المسدد',
        'interest': 'إجمالي الفائدة',
      },
      'en': {
        'title': 'Loan Calculator',
        'amount': 'Loan Amount',
        'rate': 'Annual Interest Rate (%)',
        'period': 'Period (Years)',
        'calc': 'Calculate Repayment',
        'monthly': 'Monthly Payment',
        'total': 'Total Repayment',
        'interest': 'Total Interest',
      },
      'fr': {
        'title': 'Calculateur de prêt',
        'amount': 'Montant du prêt',
        'rate': 'Taux d\'intérêt annuel (%)',
        'period': 'Durée (Années)',
        'calc': 'Calculer le remboursement',
        'monthly': 'Mensualité',
        'total': 'Remboursement total',
        'interest': 'Intérêt total',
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
                    _buildTextField(_amountController, _t('amount'), Remix.money_dollar_box_line),
                    const SizedBox(height: 16),
                    _buildTextField(_rateController, _t('rate'), Remix.percent_line),
                    const SizedBox(height: 16),
                    _buildTextField(_periodController, _t('period'), Remix.calendar_2_line),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_monthlyPayment > 0) ...[
                const SizedBox(height: 48),
                _buildSummaryCard(_t('monthly'), _monthlyPayment.toStringAsFixed(2)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildSmallResultCard(_t('total'), _totalPayment.toStringAsFixed(0))),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSmallResultCard(_t('interest'), _totalInterest.toStringAsFixed(0))),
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

  Widget _buildSummaryCard(String label, String value) {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      borderColor: AppTheme.accentGold,
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(color: AppTheme.accentGold, fontSize: 48, fontWeight: FontWeight.bold)),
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
