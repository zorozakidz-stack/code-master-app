import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final TextEditingController _amountController = TextEditingController(text: "100");
  String _fromCurrency = 'USD';
  String _toCurrency = 'DZD';
  double _result = 0.0;

  final Map<String, double> _rates = {
    'USD': 1.0,
    'EUR': 0.92,
    'DZD': 134.5,
    'SAR': 3.75,
    'EGP': 48.2,
  };

  void _convert() {
    double amount = double.tryParse(_amountController.text) ?? 0.0;
    double fromRate = _rates[_fromCurrency]!;
    double toRate = _rates[_toCurrency]!;
    
    setState(() {
      _result = (amount / fromRate) * toRate;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول العملات',
        'amount': 'المبلغ المراد تحويله',
        'from': 'من عملة',
        'to': 'إلى عملة',
        'convert': 'تحويل العملة',
        'result': 'النتيجة التقريبية:',
        'note': 'ملاحظة: أسعار الصرف ثابتة لأغراض المحاكاة.',
      },
      'en': {
        'title': 'Currency Converter',
        'amount': 'Amount to convert',
        'from': 'From Currency',
        'to': 'To Currency',
        'convert': 'Convert Currency',
        'result': 'Estimated Result:',
        'note': 'Note: Exchange rates are fixed for simulation purposes.',
      },
      'fr': {
        'title': 'Convertisseur de devises',
        'amount': 'Montant à convertir',
        'from': 'De la devise',
        'to': 'Vers la devise',
        'convert': 'Convertir',
        'result': 'Résultat estimé :',
        'note': 'Note : Les taux sont fixes pour la simulation.',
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
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: _t('amount'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        prefixIcon: const Icon(Remix.money_dollar_box_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(child: _buildCurrencyDropdown(_fromCurrency, (v) => setState(() => _fromCurrency = v!))),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Remix.arrow_left_right_line, color: AppTheme.accentGold, size: 20),
                        ),
                        Expanded(child: _buildCurrencyDropdown(_toCurrency, (v) => setState(() => _toCurrency = v!))),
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
              if (_result > 0) ...[
                const SizedBox(height: 48),
                Text(_t('result'), style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Center(
                    child: Text(
                      "${_result.toStringAsFixed(2)} $_toCurrency",
                      style: const TextStyle(color: AppTheme.accentGold, fontSize: 36, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(_t('note'), style: const TextStyle(color: Colors.white24, fontSize: 11), textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyDropdown(String value, Function(String?) onChanged) {
    return DropdownButton<String>(
      value: value,
      isExpanded: true,
      dropdownColor: AppTheme.surfaceDark,
      items: _rates.keys.map((String code) {
        return DropdownMenuItem<String>(
          value: code,
          child: Text(code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
