import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class TaxCalculatorPage extends StatefulWidget {
  const TaxCalculatorPage({super.key});

  @override
  State<TaxCalculatorPage> createState() => _TaxCalculatorPageState();
}

class _TaxCalculatorPageState extends State<TaxCalculatorPage> {
  final TextEditingController _incomeController = TextEditingController(text: "50000");
  String _selectedCountry = 'Algeria';
  double _taxAmount = 0;
  double _netIncome = 0;
  double _effectiveRate = 0;

  final Map<String, double> _taxRates = {
    'Algeria': 0.15,
    'Egypt': 0.20,
    'Saudi Arabia': 0.05,
    'UAE': 0.0,
    'France': 0.30,
    'USA': 0.25,
  };

  void _calculate() {
    double income = double.tryParse(_incomeController.text) ?? 0;
    double rate = _taxRates[_selectedCountry] ?? 0;
    
    setState(() {
      _taxAmount = income * rate;
      _netIncome = income - _taxAmount;
      _effectiveRate = rate * 100;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة الضريبة التقديرية',
        'income': 'الدخل السنوي الإجمالي',
        'country': 'الدولة (للمحاكاة)',
        'calc': 'حساب الضريبة',
        'tax': 'الضريبة المستحقة',
        'net': 'الدخل بعد الضريبة',
        'rate': 'النسبة الفعلية',
        'Algeria': 'الجزائر', 'Egypt': 'مصر', 'Saudi Arabia': 'السعودية', 'UAE': 'الإمارات', 'France': 'فرنسا', 'USA': 'أمريكا',
      },
      'en': {
        'title': 'Tax Calculator',
        'income': 'Annual Gross Income',
        'country': 'Country (Simulation)',
        'calc': 'Calculate Tax',
        'tax': 'Estimated Tax',
        'net': 'Net Income',
        'rate': 'Effective Rate',
      },
      'fr': {
        'title': 'Calculateur d\'impôts',
        'income': 'Revenu annuel brut',
        'country': 'Pays (Simulation)',
        'calc': 'Calculer',
        'tax': 'Impôt estimé',
        'net': 'Revenu net',
        'rate': 'Taux effectif',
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
                      controller: _incomeController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: _t('income'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        prefixIcon: const Icon(Remix.money_dollar_box_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(_t('country'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    DropdownButton<String>(
                      value: _selectedCountry,
                      isExpanded: true,
                      dropdownColor: AppTheme.surfaceDark,
                      items: _taxRates.keys.map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(_t(val), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCountry = val!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_netIncome > 0) ...[
                const SizedBox(height: 48),
                _buildResultItem(_t('tax'), _taxAmount.toStringAsFixed(0), AppTheme.errorRed),
                const SizedBox(height: 12),
                _buildResultItem(_t('net'), _netIncome.toStringAsFixed(0), AppTheme.successGreen),
                const SizedBox(height: 12),
                _buildResultItem(_t('rate'), "${_effectiveRate.toStringAsFixed(1)}%", AppTheme.accentGold),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultItem(String label, String value, Color color) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
