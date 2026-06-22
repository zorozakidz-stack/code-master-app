import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ad_banner.dart';

class GamesPage extends StatelessWidget {
  const GamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ساحة الألعاب', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 30),
                _buildGameCard(context, 'مبارزة الأكواد', 'واجه خصمك في معركة برمجة!', Remix.flashlight_fill, Colors.redAccent, '/games/duel'),
                _buildGameCard(context, 'القطعة المفقودة', 'أكمل الكود الناقص بسرعة!', Remix.grid_fill, Colors.blueAccent, '/games/missing-piece'),
                _buildGameCard(context, 'الرجل المشنوق (AI)', 'خمن الكلمة البرمجية قبل أن تكتمل!', Remix.emotion_line, Colors.purpleAccent, '/games/hangman'),
                const SizedBox(height: 24),
                _buildGameCard(context, 'لعبة الذاكرة', 'طابق أزواج الرموز البرمجية!', Remix.grid_fill, Colors.orangeAccent, '/games/memory'),
                _buildGameCard(context, 'قلعة الأكواد', 'مغامرة برمجية لفتح القلعة!', Remix.building_fill, Colors.greenAccent, '/games/castle'),
                const SizedBox(height: 24),
                _buildGameCard(context, 'لوحة المتصدرين', 'تصدر قائمة الأبطال!', Remix.trophy_fill, AppTheme.accentGold, '/leaderboard'),
                const AdBannerWidget(),
                const SizedBox(height: 24),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, String title, String desc, IconData icon, Color color, String route) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1), 
        borderRadius: BorderRadius.circular(24), 
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: GlassCard(
        onTap: () => context.push(route),
        child: Column(
          children: [
            Icon(icon, size: 60, color: color),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(desc, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.subtitleDark)),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }
}
