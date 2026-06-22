import 'package:flutter/material.dart';
import '../../config/theme.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('شروط الاستخدام')),
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('شروط استخدام تطبيق Code Master', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
              SizedBox(height: 20),
              Text(
                'بدخولك إلى تطبيق Code Master، فإنك توافق على الشروط التالية:\n\n'
                '1. الاستخدام المقبول:\nيجب استخدام التطبيق لأغراض تعليمية فقط. يُحظر تماماً استخدامه في أي أنشطة غير قانونية أو ضارة.\n\n'
                '2. الملكية الفكرية:\nجميع المحتويات التعليمية والأكواد والتصاميم داخل التطبيق هي ملك لـ Code Master ولا يجوز نسخها أو إعادة توزيعها بدون إذن.\n\n'
                '3. الحسابات:\nأنت مسؤول عن الحفاظ على سرية بيانات حسابك وعن كافة الأنشطة التي تتم من خلاله.\n\n'
                '4. المحتوى الخارجي:\nقد يحتوي التطبيق على روابط لمواقع خارجية، ونحن غير مسؤولين عن محتوى تلك المواقع.\n\n'
                '5. الإلغاء:\nنحتفظ بالحق في تعليق أو إلغاء وصولك للتطبيق في حال مخالفة هذه الشروط.\n\n'
                '6. التعديلات:\nقد نقوم بتعديل هذه الشروط من وقت لآخر، ويُعد استمرارك في استخدام التطبيق موافقة على التعديلات الجديدة.\n\n'
                'شكراً لثقتك بنا وبدئك رحلتك التعليمية معنا.',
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
