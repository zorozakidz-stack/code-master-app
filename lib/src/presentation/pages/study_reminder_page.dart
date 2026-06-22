import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../../services/notification_service.dart';
import '../widgets/glass_card.dart';

class StudyReminderPage extends StatefulWidget {
  const StudyReminderPage({super.key});

  @override
  State<StudyReminderPage> createState() => _StudyReminderPageState();
}

class _StudyReminderPageState extends State<StudyReminderPage> {
  bool _isEnabled = false;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 0);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isEnabled = prefs.getBool('study_reminder_enabled') ?? false;
      final hour = prefs.getInt('study_reminder_hour') ?? 20;
      final minute = prefs.getInt('study_reminder_minute') ?? 0;
      _selectedTime = TimeOfDay(hour: hour, minute: minute);
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('study_reminder_enabled', _isEnabled);
    await prefs.setInt('study_reminder_hour', _selectedTime.hour);
    await prefs.setInt('study_reminder_minute', _selectedTime.minute);

    if (_isEnabled) {
      // Schedule notification
      await NotificationService.instance.scheduleStudyReminder(
        _selectedTime.hour,
        _selectedTime.minute,
      );
    } else {
      // Cancel notification
      await NotificationService.instance.cancelStudyReminder();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('تذكير الدراسة ⏰'),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('تفعيل التذكير اليومي', style: Theme.of(context).textTheme.titleLarge),
                    Switch(
                      value: _isEnabled,
                      activeColor: AppTheme.accentGold,
                      onChanged: (value) {
                        setState(() => _isEnabled = value);
                        _saveSettings();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (_isEnabled)
                GlassCard(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _selectedTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppTheme.accentGold,
                              onPrimary: Colors.black,
                              surface: AppTheme.surfaceDark,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setState(() => _selectedTime = time);
                      _saveSettings();
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('وقت التذكير', style: Theme.of(context).textTheme.titleLarge),
                      Row(
                        children: [
                          Text(
                            _selectedTime.format(context),
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.accentGold),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Remix.time_line, color: AppTheme.accentGold),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
              const Text(
                'حان وقت الدراسة! 5 دقائق فقط تكفي لحماية سلسلتك 🔥',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
