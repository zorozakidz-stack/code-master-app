import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Remix.vip_crown_line, color: AppTheme.accentGold),
            SizedBox(width: 10),
            Text('خطط الاشتراك'),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildPlanCard(
                'الخطة المجانية',
                '0\$',
                ['وصول للدروس الأساسية', 'تحديات يومية محدودة', 'إعلانات'],
                false,
              ),
              const SizedBox(height: 20),
              _buildPlanCard(
                'خطة المحترف (Pro)',
                '9.99\$/شهر',
                ['كافة الدروس والمشاريع', 'بدون إعلانات', 'شهادات رقمية', 'دعم فني سريع'],
                true,
              ),
              const SizedBox(height: 20),
              _buildPlanCard(
                'خطة النخبة (Elite)',
                '99\$/سنة',
                ['كل ميزات Pro', 'استشارات خاصة', 'نسخة ورقية للشهادات', 'دخول لغرف النخبة'],
                false,
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(String name, String price, List<String> features, bool isFeatured) {
    return GlassCard(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          if (isFeatured)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.accentGold, borderRadius: BorderRadius.circular(20)),
              child: const Text('الأكثر طلباً', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(price, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          const SizedBox(height: 20),
          Column(
            children: features.map((f) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(Remix.check_line, color: AppTheme.successGreen, size: 18),
                  const SizedBox(width: 10),
                  Text(f, style: const TextStyle(fontSize: 14, color: Colors.white70)),
                ],
              ),
            )).toList(),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: isFeatured ? AppTheme.accentGold : Colors.white10,
                foregroundColor: Colors.white,
              ),
              child: const Text('اشترك الآن', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: isFeatured ? 200.ms : 0.ms).scale();
  }
}
