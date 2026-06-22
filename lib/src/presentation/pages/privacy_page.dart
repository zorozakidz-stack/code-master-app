import 'package:flutter/material.dart';
import '../../config/theme.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('سياسة الخصوصية')),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('سياسة الخصوصية لـ Code Master', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
              SizedBox(height: 20),
              Text(
                'نحن في Code Master نولي أهمية قصوى لخصوصيتك. توضح هذه السياسة كيف نقوم بجمع واستخدام وحماية معلوماتك الشخصية.\n\n'
                '1. جمع البيانات:\nنقوم بجمع المعلومات التي تقدمها لنا مباشرة عند إنشاء حساب، مثل الاسم والبريد الإلكتروني. كما نجمع بيانات حول تقدمك التعليمي لتخصيص تجربتك.\n\n'
                '2. استخدام البيانات:\nتستخدم البيانات لتحسين جودة المحتوى التعليمي، تقديم تحديات مخصصة، وإرسال تنبيهات هامة حول حسابك.\n\n'
                '3. حماية البيانات:\nنستخدم أحدث تقنيات التشفير لضمان أمن بياناتك ومنع الوصول غير المصرح به.\n\n'
                '4. مشاركة البيانات:\nلا نقوم ببيع أو تأجير بياناتك لأطراف ثالثة لأغراض تسويقية.\n\n'
                '5. حقوقك:\nلك الحق في الوصول إلى بياناتك، تعديلها، أو طلب حذفها في أي وقت عبر إعدادات التطبيق.\n\n'
                'باستخدامك للتطبيق، فإنك توافق على سياسة الخصوصية هذه. نحن نحتفظ بالحق في تحديثها دورياً.',
                style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.8),
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
