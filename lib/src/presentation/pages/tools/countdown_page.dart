import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:async';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class CountdownPage extends StatefulWidget {
  const CountdownPage({super.key});

  @override
  State<CountdownPage> createState() => _CountdownPageState();
}

class _CountdownPageState extends State<CountdownPage> {
  DateTime? _targetDate;
  Timer? _timer;
  Duration _timeLeft = Duration.zero;

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_targetDate != null) {
        setState(() {
          _timeLeft = _targetDate!.difference(DateTime.now());
          if (_timeLeft.isNegative) {
            _timeLeft = Duration.zero;
            _timer?.cancel();
          }
        });
      }
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'عداد تنازلي',
        'select': 'اختر التاريخ والوقت',
        'remaining': 'الوقت المتبقي:',
        'days': 'يوم',
        'hours': 'ساعة',
        'minutes': 'دقيقة',
        'seconds': 'ثانية',
        'finished': 'انتهى الوقت!',
      },
      'en': {
        'title': 'Countdown Timer',
        'select': 'Select Date & Time',
        'remaining': 'Time Remaining:',
        'days': 'Days',
        'hours': 'Hours',
        'minutes': 'Minutes',
        'seconds': 'Seconds',
        'finished': 'Time is up!',
      },
      'fr': {
        'title': 'Compte à rebours',
        'select': 'Choisir date et heure',
        'remaining': 'Temps restant :',
        'days': 'Jours',
        'hours': 'Heures',
        'minutes': 'Minutes',
        'seconds': 'Secondes',
        'finished': 'Temps écoulé !',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date != null && mounted) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time != null) {
                      setState(() {
                        _targetDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                        _startCountdown();
                      });
                    }
                  }
                },
                child: Row(
                  children: [
                    const Icon(Remix.time_line, color: AppTheme.accentGold),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_t('select'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                          Text(
                            _targetDate == null ? "-- / -- / ----" : _targetDate.toString().split('.')[0],
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Remix.arrow_down_s_line, color: Colors.white24),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              if (_targetDate != null) ...[
                Text(_t('remaining'), style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 32),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildTimeBox(_timeLeft.inDays.toString(), _t('days')),
                    _buildTimeBox((_timeLeft.inHours % 24).toString(), _t('hours')),
                    _buildTimeBox((_timeLeft.inMinutes % 60).toString(), _t('minutes')),
                    _buildTimeBox((_timeLeft.inSeconds % 60).toString(), _t('seconds')),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeBox(String value, String label) {
    return Container(
      width: 80,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(color: AppTheme.accentGold, fontSize: 28, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }
}
