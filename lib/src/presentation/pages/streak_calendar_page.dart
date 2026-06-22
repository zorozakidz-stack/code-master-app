import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class StreakCalendarPage extends StatelessWidget {
  const StreakCalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Remix.flashlight_fill, color: AppTheme.errorRed),
            SizedBox(width: 10),
            Text('أيام التعلم'),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildStreakStats(),
              const SizedBox(height: 30),
              _buildCalendar(),
              const SizedBox(height: 35),
              const Align(
                alignment: Alignment.centerRight,
                child: Text('مكافآت الاستمرارية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 15),
              _buildStreakRewards(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakStats() {
    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('7 أيام', 'Streak الحالي', Remix.flashlight_fill, AppTheme.errorRed),
          _buildStatItem('15 يوم', 'أفضل Streak', Remix.award_fill, AppTheme.accentGold),
          _buildStatItem('85 يوماً', 'مجموع الأيام', Remix.calendar_check_fill, Colors.blue),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1);
  }

  Widget _buildStatItem(String val, String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 9, color: Colors.white54)),
      ],
    );
  }

  Widget _buildCalendar() {
    return GlassCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Remix.arrow_left_s_line),
              Text('مايو 2026', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Icon(Remix.arrow_right_s_line),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: 31,
            itemBuilder: (context, index) {
              int day = index + 1;
              Color dayColor = Colors.white10;
              if (day < 10) dayColor = AppTheme.successGreen.withOpacity(0.4);
              if (day == 12) dayColor = AppTheme.accentGold;
              if (day > 15 && day < 20) dayColor = Colors.orange.withOpacity(0.3);

              return Container(
                decoration: BoxDecoration(color: dayColor, borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text('$day', style: const TextStyle(fontSize: 12))),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).scale();
  }

  Widget _buildStreakRewards() {
    final rewards = [
      {'days': '3 أيام', 'prize': '+20 كوينز', 'done': true},
      {'days': '7 أيام', 'prize': '+50 كوينز', 'done': true},
      {'days': '14 يوم', 'prize': '+100 كوينز + وسام', 'done': false},
      {'days': '30 يوم', 'prize': '+250 كوينز + وسام نادر', 'done': false},
    ];

    return Column(
      children: rewards.map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
          child: ListTile(
            leading: Icon(r['done'] as bool ? Remix.checkbox_circle_fill : Remix.lock_line, color: r['done'] as bool ? AppTheme.successGreen : Colors.white24),
            title: Text(r['days'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(r['prize'] as String, style: const TextStyle(fontSize: 11, color: AppTheme.accentGold)),
          ),
        ),
      )).toList(),
    ).animate().fadeIn(delay: 600.ms);
  }
}
