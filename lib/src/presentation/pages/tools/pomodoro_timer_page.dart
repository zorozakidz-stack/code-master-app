import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:async';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class PomodoroTimerPage extends StatefulWidget {
  const PomodoroTimerPage({super.key});

  @override
  State<PomodoroTimerPage> createState() => _PomodoroTimerPageState();
}

class _PomodoroTimerPageState extends State<PomodoroTimerPage> {
  int _selectedMinutes = 25;
  int _secondsLeft = 25 * 60;
  Timer? _timer;
  bool _isActive = false;

  void _startTimer() {
    if (_isActive) return;
    setState(() => _isActive = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          _timer?.cancel();
          _isActive = false;
        }
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isActive = false);
  }

  void _resetTimer() {
    _stopTimer();
    setState(() => _secondsLeft = _selectedMinutes * 60);
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مؤقت Pomodoro',
        'start': 'ابدأ',
        'stop': 'توقف',
        'reset': 'إعادة',
        'minutes': 'دقيقة',
        'session': 'مدة الجلسة',
      },
      'en': {
        'title': 'Pomodoro Timer',
        'start': 'Start',
        'stop': 'Stop',
        'reset': 'Reset',
        'minutes': 'Minutes',
        'session': 'Session Duration',
      },
      'fr': {
        'title': 'Minuteur Pomodoro',
        'start': 'Démarrer',
        'stop': 'Arrêter',
        'reset': 'Réinitialiser',
        'minutes': 'Minutes',
        'session': 'Durée de la session',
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
    double progress = _secondsLeft / (_selectedMinutes * 60);

    return Scaffold(
      appBar: AppBar(title: Text(_t('title'))),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlassCard(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 250,
                          height: 250,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
                          ),
                        ),
                        Text(
                          _formatTime(_secondsLeft),
                          style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildButton(_isActive ? _t('stop') : _t('start'), _isActive ? Remix.stop_line : Remix.play_line, _isActive ? _stopTimer : _startTimer, _isActive ? AppTheme.errorRed : AppTheme.successGreen),
                        const SizedBox(width: 16),
                        _buildButton(_t('reset'), Remix.refresh_line, _resetTimer, Colors.white24),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_t('session'), style: const TextStyle(color: Colors.white70)),
                    DropdownButton<int>(
                      value: _selectedMinutes,
                      dropdownColor: AppTheme.surfaceDark,
                      items: [15, 25, 45, 60].map((int val) {
                        return DropdownMenuItem<int>(
                          value: val,
                          child: Text("$val ${_t('minutes')}", style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                        );
                      }).toList(),
                      onChanged: _isActive ? null : (val) {
                        setState(() {
                          _selectedMinutes = val!;
                          _secondsLeft = _selectedMinutes * 60;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String label, IconData icon, VoidCallback onPressed, Color color) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: color == Colors.white24 ? Colors.white70 : Colors.black,
        minimumSize: const Size(120, 50),
      ),
    );
  }
}
