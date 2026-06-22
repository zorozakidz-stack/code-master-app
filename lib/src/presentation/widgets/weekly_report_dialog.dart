import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import 'glass_card.dart';

class WeeklyReportDialog extends StatelessWidget {
  final int lessonsCompleted;
  final int xpEarned;
  final int streakDays;
  final String globalRank;

  const WeeklyReportDialog({
    super.key,
    required this.lessonsCompleted,
    required this.xpEarned,
    required this.streakDays,
    required this.globalRank,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Remix.bar_chart_box_line, color: AppTheme.accentGold, size: 64)
                .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 16),
            Text(
              'تقريرك الأسبوعي 📊',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 32),
            _buildStatRow(context, '📚', 'أكملت $lessonsCompleted درساً هذا الأسبوع'),
            const SizedBox(height: 16),
            _buildStatRow(context, '⭐', 'ربحت $xpEarned XP'),
            const SizedBox(height: 16),
            _buildStatRow(context, '🔥', 'حافظت على Streak لمدة $streakDays أيام'),
            const SizedBox(height: 16),
            _buildStatRow(context, '🏆', 'أنت في المركز #$globalRank عالمياً'),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('أحسنت!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
