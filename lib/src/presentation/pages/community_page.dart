import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;
        final screenWidth = MediaQuery.of(context).size.width;
        final bannerHeight = screenWidth > 600 ? 250.0 : 180.0;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHeroBanner(context, screenWidth, bannerHeight, dataSaverEnabled: state.dataSaverEnabled),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatsCards(context),
                          const SizedBox(height: 48),
                          Text('لوحة الصدارة 🏆', style: Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 24),
                          _buildLeaderboard(context, dataSaverEnabled: state.dataSaverEnabled),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner(BuildContext context, double width, double height, {bool dataSaverEnabled = false}) {
    return Stack(
      children: [
        _buildResponsiveImage('assets/images/community_banner.png', width, height, dataSaver: dataSaverEnabled),
        Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withValues(alpha: 0.9), Colors.transparent],
            ),
          ),
        ),
        Positioned(
          bottom: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المجتمع 🤝', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28, color: Colors.white)),
              Text('تفاعل مع المبرمجين وتصدر القائمة', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            ],
          ),
        ),
        const Positioned(top: 10, left: 10, child: BackButton(color: Colors.white)),
      ],
    );
  }

  Widget _buildStatsCards(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildStatCard(context, 'نشط الآن', '150+', Remix.team_fill, Colors.greenAccent)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard(context, 'مشاركات اليوم', '42', Remix.chat_smile_2_fill, Colors.blueAccent)),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String val, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 12),
          Text(val, style: Theme.of(context).textTheme.headlineMedium),
          Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildLeaderboard(BuildContext context, {bool dataSaverEnabled = false}) {
    final winners = [
      {'name': 'ياسين أحمد', 'xp': '2500 XP', 'img': 'https://api.dicebear.com/7.x/avataaars/svg?seed=Yassin'},
      {'name': 'سارة محمد', 'xp': '2350 XP', 'img': 'https://api.dicebear.com/7.x/avataaars/svg?seed=Sara'},
      {'name': 'عمر خالد', 'xp': '2100 XP', 'img': 'https://api.dicebear.com/7.x/avataaars/svg?seed=Omar'},
    ];

    return Column(
      children: winners.asMap().entries.map((entry) {
        int idx = entry.key;
        var winner = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Text('${idx + 1}', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.accentGold)),
                const SizedBox(width: 20),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: idx == 0 ? AppTheme.accentGold : Colors.transparent, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white10,
                    backgroundImage: dataSaverEnabled
                        ? null
                        : NetworkImage(winner['img']!),
                    child: dataSaverEnabled
                        ? const Icon(Remix.user_line, color: Colors.white38, size: 20)
                        : null,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(child: Text(winner['name']!, style: Theme.of(context).textTheme.titleMedium)),
                Text(winner['xp']!, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
      }).toList(),
    ).animate().fadeIn();
  }

  Widget _buildResponsiveImage(String path, double width, double height, {bool? dataSaver}) {
    final isDataSaver = dataSaver ?? false;
    if (isDataSaver) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppTheme.goldGradient.colors.map((c) => c.withOpacity(0.2)).toList(),
            begin: AppTheme.goldGradient.begin,
            end: AppTheme.goldGradient.end,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(child: Icon(Remix.image_line, color: Colors.white24, size: 24)),
      );
    }
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(gradient: AppTheme.goldGradient),
          child: const Center(child: Icon(Remix.image_line, color: Colors.white, size: 30)),
        );
      },
    );
  }
}
