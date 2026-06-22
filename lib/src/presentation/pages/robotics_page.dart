import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class RoboticsPage extends StatelessWidget {
  const RoboticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;
        final screenWidth = MediaQuery.of(context).size.width;
        final bannerHeight = screenWidth > 600 ? 280.0 : 220.0;
        final crossAxisCount = screenWidth < 500 ? 1 : 2;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeroBanner(context, screenWidth, bannerHeight),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(context, 'تعلم هندسة الروبوتات', Remix.robot_2_line),
                          const SizedBox(height: 24),
                          _buildRoboticsGrid(context, crossAxisCount),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner(BuildContext context, double width, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
            child: _buildResponsiveImage('assets/images/robotics_banner.png', width, height),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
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
                Text('الروبوتات 🤖', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 32)),
                const SizedBox(height: 4),
                Text('اجمع بين الميكانيكا، الإلكترونيات، والبرمجة', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
              ],
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: IconButton(
              icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 32),
              onPressed: () => context.pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.accentGold, size: 24),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
      ],
    );
  }

  Widget _buildRoboticsGrid(BuildContext context, int crossAxisCount) {
    final topics = [
      {'name': 'أساسيات الروبوتات', 'desc': 'مدخل شامل إلى المتحكمات والمحركات', 'img': 'assets/images/robotics_banner.png'},
      {'name': 'نظام ROS', 'desc': 'نظام تشغيل الروبوتات المتقدم للمحترفين', 'img': 'assets/images/robotics_banner.png'},
      {'name': 'الرؤية الحاسوبية', 'desc': 'جعل الروبوت يرى ويفهم ما حوله بذكاء', 'img': 'assets/images/ai_mentor_banner.png'},
      {'name': 'أجهزة Arduino/ESP', 'desc': 'بناء عقل الروبوت المادي والتحكم فيه', 'img': 'assets/images/iot_banner.png'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16, // Mission 1
        mainAxisSpacing: 16, // Mission 1
        childAspectRatio: 1.3,
      ),
      itemCount: topics.length,
      itemBuilder: (context, index) {
        final t = topics[index];
        return GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                  child: _buildResponsiveImage(t['img']!, double.infinity, double.infinity),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(t['name']!, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(t['desc']!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: (index * 100).ms).scale(begin: const Offset(0.9, 0.9));
      },
    );
  }

  Widget _buildResponsiveImage(String path, double width, double height) {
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
