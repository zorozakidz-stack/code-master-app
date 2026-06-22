import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class AgeCalculatorPage extends StatefulWidget {
  const AgeCalculatorPage({super.key});

  @override
  State<AgeCalculatorPage> createState() => _AgeCalculatorPageState();
}

class _AgeCalculatorPageState extends State<AgeCalculatorPage> {
  DateTime? _selectedDate;
  Map<String, int>? _ageResult;

  void _calculateAge() {
    if (_selectedDate == null) return;

    DateTime now = DateTime.now();
    int years = now.year - _selectedDate!.year;
    int months = now.month - _selectedDate!.month;
    int days = now.day - _selectedDate!.day;

    if (days < 0) {
      months--;
      days += DateTime(now.year, now.month, 0).day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }

    setState(() {
      _ageResult = {'years': years, 'months': months, 'days': days};
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة العمر',
        'select': 'اختر تاريخ الميلاد',
        'calc': 'احسب العمر',
        'result': 'عمرك الحالي:',
        'years': 'سنة',
        'months': 'شهر',
        'days': 'يوم',
      },
      'en': {
        'title': 'Age Calculator',
        'select': 'Select Birth Date',
        'calc': 'Calculate Age',
        'result': 'Your Current Age:',
        'years': 'Years',
        'months': 'Months',
        'days': 'Days',
      },
      'fr': {
        'title': 'Calculateur d\'âge',
        'select': 'Choisir la date de naissance',
        'calc': 'Calculer l\'âge',
        'result': 'Votre âge actuel :',
        'years': 'Ans',
        'months': 'Mois',
        'days': 'Jours',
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
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    builder: (context, child) => Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.dark(primary: AppTheme.accentGold, onPrimary: Colors.black, surface: AppTheme.surfaceDark, onSurface: Colors.white),
                      ),
                      child: child!,
                    ),
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
                child: Row(
                  children: [
                    const Icon(Remix.calendar_2_line, color: AppTheme.accentGold),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t('select'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        Text(
                          _selectedDate == null ? "-- / -- / ----" : "${_selectedDate!.day} / ${_selectedDate!.month} / ${_selectedDate!.year}",
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Remix.arrow_down_s_line, color: Colors.white24),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _selectedDate == null ? null : _calculateAge,
                child: Text(_t('calc')),
              ),
              if (_ageResult != null) ...[
                const SizedBox(height: 40),
                Text(_t('result'), style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _buildResultItem("${_ageResult!['years']}", _t('years')),
                    const SizedBox(width: 12),
                    _buildResultItem("${_ageResult!['months']}", _t('months')),
                    const SizedBox(width: 12),
                    _buildResultItem("${_ageResult!['days']}", _t('days')),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultItem(String value, String label) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: AppTheme.accentGold, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
