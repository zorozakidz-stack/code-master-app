import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, String>> faqs = [
      {'q': 'كيف أبدأ تعلم لغة Python؟', 'a': 'توجه إلى قسم "التعلم" واختر مسار Python. ابدأ بالدروس الأساسية ثم انتقل للمشاريع التطبيقية.'},
      {'q': 'كيف أحصل على كوينز (عملات)؟', 'a': 'يمكنك الحصول على الكوينز عبر إكمال الدروس، حل التحديات اليومية، أو مشاهدة الإعلانات في المتجر.'},
      {'q': 'كيف يمكنني تغيير لغة التطبيق؟', 'a': 'من الملف الشخصي، اذهب إلى الإعدادات المتقدمة وستجد خيار تغيير اللغة.'},
      {'q': 'هل التطبيق مجاني بالكامل؟', 'a': 'نعم، المحتوى التعليمي الأساسي مجاني. هناك ميزات إضافية وشهادات احترافية اختيارية مدفوعة.'},
      {'q': 'كيف أصل إلى المختبر البرمجي؟', 'a': 'اضغط على أيقونة "Lab" في شريط التنقل السفلي للبدء في كتابة وتجربة الأكواد.'},
      {'q': 'هل يمكنني الدراسة بدون إنترنت؟', 'a': 'التطبيق يدعم تخزين الدروس التي قمت بفتحها مسبقاً، ولكن بعض الميزات تتطلب اتصالاً.'},
      {'q': 'كيف أحصل على شهادة؟', 'a': 'عند إكمال كافة دروس مسار معين، سيظهر لك خيار إصدار الشهادة في صفحة الشهادات.'},
      {'q': 'واجهت مشكلة في الكود، ماذا أفعل؟', 'a': 'يمكنك سؤال "المعلم الذكي" في الصفحة الرئيسية أو مراجعة قسم المساعدة في المجتمع.'},
      {'q': 'كيف أحذف حسابي؟', 'a': 'من الإعدادات المتقدمة > إدارة البيانات > حذف الحساب نهائياً.'},
      {'q': 'كيف أتواصل مع الإدارة؟', 'a': 'استخدم زر "تواصل معنا" أسفل صفحة المساعدة وسنرد عليك في أقرب وقت.'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Remix.question_answer_line, color: AppTheme.accentGold),
            SizedBox(width: 10),
            Text('المساعدة والدعم'),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('الأسئلة الشائعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              ...faqs.map((f) => _buildFaqTile(f['q']!, f['a']!)).toList(),
              const SizedBox(height: 40),
              _buildContactButton(context),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqTile(String q, String a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          iconColor: AppTheme.accentGold,
          collapsedIconColor: Colors.white54,
          title: Text(q, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Text(a, style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.5)),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildContactButton(BuildContext context) {
    return GlassCard(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم إضافة الدعم المباشر قريباً!'))),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Remix.mail_send_line, color: AppTheme.accentGold),
          SizedBox(width: 15),
          Text('تواصل معنا عبر البريد', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }
}
