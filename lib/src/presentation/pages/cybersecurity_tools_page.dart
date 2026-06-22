import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class CybersecurityToolsPage extends StatelessWidget {
  const CybersecurityToolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;
        final screenWidth = MediaQuery.of(context).size.width;
        final bannerHeight = screenWidth > 600 ? 280.0 : 220.0;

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
                          _buildToolSection(context, 'أدوات الاستطلاع (Recon)', [
                            {'name': 'Nmap', 'desc': 'فحص الشبكات النشطة وكشف المنافذ المفتوحة.', 'icon': Remix.radar_line},
                            {'name': 'Shodan', 'desc': 'محرك بحث متطور للأجهزة المتصلة بالإنترنت.', 'icon': Remix.global_line},
                          ]),
                          const SizedBox(height: 48), // Mission 1
                          _buildToolSection(context, 'أدوات الفحص (Scanning)', [
                            {'name': 'Nessus', 'desc': 'أداة احترافية وشاملة لفحص الثغرات الأمنية.', 'icon': Remix.shield_flash_line},
                            {'name': 'OpenVAS', 'desc': 'نظام فحص ثغرات قوي ومفتوح المصدر.', 'icon': Remix.scan_2_line},
                          ]),
                          const SizedBox(height: 48), // Mission 1
                          _buildToolSection(context, 'أدوات الاستغلال (Exploitation)', [
                            {'name': 'Metasploit', 'desc': 'إطار العمل الأشهر لاختبار وتطوير الاختراق.', 'icon': Remix.bug_2_line},
                            {'name': 'ExploitDB', 'desc': 'أكبر مستودع لأكواد استغلال الثغرات عالمياً.', 'icon': Remix.database_2_line},
                          ]),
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
            child: _buildResponsiveImage('assets/images/tools_banner.png', width, height),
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
                Text('أدوات الأمن السيبراني 🛡️', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 32)),
                const SizedBox(height: 4),
                Text('ترسانة أدوات اختبار الاختراق والحماية المتقدمة', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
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

  Widget _buildToolSection(BuildContext context, String title, List<Map<String, dynamic>> tools) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Remix.shield_keyhole_fill, color: AppTheme.accentGold, size: 24),
            const SizedBox(width: 12),
            Text(title, style: Theme.of(context).textTheme.headlineLarge),
          ],
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: tools.length,
          itemBuilder: (context, index) {
            final t = tools[index];
            return GlassCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold.withValues(alpha: 0.05),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                      ),
                      child: Center(child: Icon(t['icon'] as IconData, color: AppTheme.accentGold, size: 40)),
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
                          Text(t['desc']!, style: const TextStyle(fontSize: 10, color: Colors.white54), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0);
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
