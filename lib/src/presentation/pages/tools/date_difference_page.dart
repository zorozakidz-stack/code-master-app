import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class DateDifferencePage extends StatefulWidget {
  const DateDifferencePage({super.key});

  @override
  State<DateDifferencePage> createState() => _DateDifferencePageState();
}

class _DateDifferencePageState extends State<DateDifferencePage> {
  DateTime _date1 = DateTime.now();
  DateTime _date2 = DateTime.now().add(const Duration(days: 7));
  String _result = "";

  void _calculate() {
    final difference = _date2.difference(_date1).inDays.abs();
    final weeks = difference ~/ 7;
    final remainingDays = difference % 7;

    setState(() {
      _result = "${_t('diff')}: $difference ${_t('days')} ($weeks ${_t('weeks')} ${_t('and')} $remainingDays ${_t('days')})";
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'حاسبة فرق التاريخ',
        'date1': 'التاريخ الأول',
        'date2': 'التاريخ الثاني',
        'calc': 'احسب الفرق',
        'diff': 'الفرق',
        'days': 'يوم',
        'weeks': 'أسبوع',
        'and': 'و',
      },
      'en': {
        'title': 'Date Difference',
        'date1': 'First Date',
        'date2': 'Second Date',
        'calc': 'Calculate Difference',
        'diff': 'Difference',
        'days': 'Days',
        'weeks': 'Weeks',
        'and': 'and',
      },
      'fr': {
        'title': 'Différence de date',
        'date1': 'Première date',
        'date2': 'Deuxième date',
        'calc': 'Calculer la différence',
        'diff': 'Différence',
        'days': 'Jours',
        'weeks': 'Semaines',
        'and': 'et',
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
              _buildDatePicker(_t('date1'), _date1, (d) => setState(() => _date1 = d)),
              const SizedBox(height: 16),
              _buildDatePicker(_t('date2'), _date2, (d) => setState(() => _date2 = d)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _calculate,
                child: Text(_t('calc')),
              ),
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 48),
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      _result,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.accentGold, fontSize: 22, fontWeight: FontWeight.bold),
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

  Widget _buildDatePicker(String label, DateTime date, Function(DateTime) onSelect) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(primary: AppTheme.accentGold, onPrimary: Colors.black, surface: AppTheme.surfaceDark, onSurface: Colors.white),
            ),
            child: child!,
          ),
        );
        if (d != null) onSelect(d);
      },
      child: Row(
        children: [
          const Icon(Remix.calendar_check_line, color: AppTheme.accentGold),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              Text("${date.day} / ${date.month} / ${date.year}", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const Spacer(),
          const Icon(Remix.arrow_down_s_line, color: Colors.white24),
        ],
      ),
    );
  }
}
