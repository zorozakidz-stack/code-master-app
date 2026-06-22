import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeroSection(context, isMobile),
              _buildFeaturesSection(context, isMobile),
              _buildStatsSection(context, isMobile),
              _buildDownloadSection(context, isMobile),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 100, vertical: 80),
      child: Column(
        children: [
          const Icon(Remix.command_fill, size: 120, color: AppTheme.accentGold)
              .animate()
              .scale(duration: 800.ms, curve: Curves.elasticOut)
              .fadeIn(),
          const SizedBox(height: 30),
          const Text(
            'Code Master - سيد البرمجة',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
          ).animate().slideY(begin: 0.3).fadeIn(),
          const SizedBox(height: 20),
          const Text(
            'الموسوعة التقنية الشاملة. تعلم البرمجة، الأمن السيبراني، الذكاء الاصطناعي، وكل ما يتعلق بالتكنولوجيا بمحتوى عربي احترافي.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.white54, height: 1.6),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildButton('تحميل التطبيق', AppTheme.accentGold, Colors.black),
              const SizedBox(width: 20),
              _buildButton('تعرف على الميزات', Colors.white10, Colors.white),
            ],
          ).animate().fadeIn(delay: 600.ms),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 100, vertical: 60),
      color: Colors.black26,
      child: Column(
        children: [
          const Text('لماذا كود ماستر؟', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
          const SizedBox(height: 50),
          isMobile 
            ? Column(children: _getFeatureCards())
            : Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: _getFeatureCards()),
        ],
      ),
    );
  }

  List<Widget> _getFeatureCards() {
    return [
      _buildFeatureCard(Remix.book_3_line, '📚 15 مساراً تعليمياً', 'أكثر من 484 درساً تفاعلياً بجودة عالية'),
      _buildFeatureCard(Remix.gamepad_line, '🎮 ألعاب تفاعلية', 'تعلم البرمجة بطريقة ممتعة ومبسطة'),
      _buildFeatureCard(Remix.team_line, '👥 مجتمع متفاعل', 'تحدى أصدقائك وتصدر لوحة المتصدرين'),
    ];
  }

  Widget _buildFeatureCard(IconData icon, String title, String desc) {
    return Container(
      width: 280,
      margin: const EdgeInsets.all(10),
      child: GlassCard(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Icon(icon, size: 50, color: AppTheme.accentGold),
            const SizedBox(height: 20),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, bool isMobile) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('484+', 'درساً تعليمياً'),
          _buildStatItem('360+', 'سؤال تحدي'),
          _buildStatItem('30+', 'مشروعاً تطبيقياً'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String val, String label) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
        Text(label, style: const TextStyle(color: Colors.white38)),
      ],
    );
  }

  Widget _buildDownloadSection(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 100, vertical: 80),
      color: Colors.black38,
      child: Column(
        children: [
          const Text('ابدأ رحلتك اليوم', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 40),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: [
              _buildDownloadButton(Remix.android_fill, 'تحميل للأندرويد', Colors.green),
              _buildDownloadButton(Remix.apple_fill, 'قريباً على iOS', Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(border: Border.all(color: color.withOpacity(0.5)), borderRadius: BorderRadius.circular(15), color: color.withOpacity(0.1)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('© 2026 Code Master. جميع الحقوق محفوظة.', style: TextStyle(color: Colors.white24, fontSize: 12)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _footerLink('سياسة الخصوصية'),
              _footerLink('شروط الاستخدام'),
              _footerLink('اتصل بنا'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footerLink(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
    );
  }

  Widget _buildButton(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(15)),
      child: Text(label, style: TextStyle(color: text, fontWeight: FontWeight.bold)),
    );
  }
}
