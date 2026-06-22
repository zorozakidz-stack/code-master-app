import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('حول Code Master')),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(Icons.code_rounded, size: 80, color: AppTheme.accentGold)
                  .animate().scale(duration: 800.ms, curve: Curves.elasticOut),
              const SizedBox(height: 15),
              const Text('Code Master', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text('إصدار 2.0.0', style: TextStyle(fontSize: 12, color: Colors.white38)),
              const SizedBox(height: 40),
              
              GlassCard(
                child: Column(
                  children: const [
                    Text(
                      'Code Master هي منصة تعليمية شاملة تهدف لتمكين الشباب العربي من احتراف البرمجة والتقنيات الحديثة من خلال تجربة تفاعلية ممتعة ومحتوى غني.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, height: 1.6, color: Colors.white70),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms),
              
              const SizedBox(height: 30),
              _buildAboutTile('مهمتنا', 'تبسيط العلوم التقنية وتوفيرها للجميع بأعلى جودة.', Remix.flag_line),
              _buildAboutTile('رؤيتنا', 'أن نكون المنصة الأولى عربياً في صناعة المبدعين تقنياً.', Remix.eye_line),
              
              const SizedBox(height: 40),
              const Text('تابعنا على', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSocialIcon(Remix.facebook_fill),
                  _buildSocialIcon(Remix.twitter_fill),
                  _buildSocialIcon(Remix.github_fill),
                  _buildSocialIcon(Remix.linkedin_fill),
                ],
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutTile(String title, String desc, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: GlassCard(
        child: ListTile(
          leading: Icon(icon, color: AppTheme.accentGold),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Text(desc, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        ),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        borderRadius: 50,
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
