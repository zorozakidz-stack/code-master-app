import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:workmanager/workmanager.dart';
import 'dart:math';

class WidgetService {
  static final WidgetService instance = WidgetService._internal();
  factory WidgetService() => instance;
  WidgetService._internal();

  static const String _androidWidgetName = 'CodeMasterWidgetProvider';

  final List<Map<String, String>> _contents = [
    // 6 AM - 12 PM
    {'title': 'صباح الخير! ابدأ يومك بـ 10 دقائق برمجة', 'desc': 'درس Python اليوم بانتظارك', 'img': 'widget_01.png'},
    {'title': 'كل مبرمج عظيم بدأ من الصفر', 'desc': 'استمر... أنت على الطريق الصحيح', 'img': 'widget_02.png'},
    {'title': 'الفرق بين المستحيل والممكن هو الإصرار', 'desc': 'لا تستسلم أبداً', 'img': 'widget_03.png'},
    {'title': 'أنت على بعد خطوة من الاحتراف', 'desc': 'لا تتوقف الآن!', 'img': 'widget_04.png'},
    {'title': 'هدف اليوم: أكمل 3 دروس واربح 50 XP', 'desc': 'ابدأ الآن وحقق هدفك', 'img': 'widget_05.png'},
    {'title': 'كل خطوة تخطوها تقربك من هدفك', 'desc': 'استمر في التعلم', 'img': 'widget_06.png'},
    
    // 12 PM - 6 PM
    {'title': 'تحدي اليوم: أصلح 5 أخطاء في Python', 'desc': 'اضغط للدخول في المبارزة', 'img': 'widget_07.png'},
    {'title': 'القطعة المفقودة: أكمل الكود', 'desc': 'اختبر معرفتك الآن', 'img': 'widget_08.png'},
    {'title': 'لم تلعب اليوم! جرب لعبة قلعة الأكواد', 'desc': 'تعلم واستمتع في آن واحد', 'img': 'widget_09.png'},
    {'title': 'بطولة Python بعد 3 أيام', 'desc': 'سجل الآن وكن البطل', 'img': 'widget_10.png'},
    {'title': 'تحدى صديقاً في مبارزة أكواد!', 'desc': 'من الأفضل في البرمجة؟', 'img': 'widget_11.png'},
    {'title': 'تحدي الأسبوع: حل 50 تمريناً', 'desc': 'كم أكملت حتى الآن؟', 'img': 'widget_12.png'},

    // 6 PM - 12 AM
    {'title': 'لم تدرس اليوم! 5 دقائق فقط تكفي', 'desc': 'لا تكسر سلسلة التقدم', 'img': 'widget_13.png'},
    {'title': 'الكود النظيف يقرأ مثل النثر الجيد', 'desc': '- Robert C. Martin', 'img': 'widget_14.png'},
    {'title': 'هل تعلم؟ Python سُميت نسبة لـ Monty Python', 'desc': 'وليس نسبة للثعبان!', 'img': 'widget_15.png'},
    {'title': 'آخر درس: المتغيرات في Python', 'desc': 'أكمله الآن!', 'img': 'widget_16.png'},
    {'title': 'نصيحة: استخدم Ctrl+Z للتراجع', 'desc': 'أفضل صديق للمبرمج', 'img': 'widget_17.png'},
    {'title': 'راجع ما تعلمته اليوم', 'desc': 'المراجعة تثبت المعلومات', 'img': 'widget_18.png'},

    // Prayer Times / Spiritual
    {'title': 'حان وقت الصلاة', 'desc': 'خذ استراحة قصيرة للصلاة', 'img': 'widget_19.png'},
    {'title': 'سبحان من علم الإنسان ما لم يعلم', 'desc': 'العلم نور من الله', 'img': 'widget_20.png'},
    {'title': 'بسم الله، ابدأ درسك بنية صالحة', 'desc': 'بالعلم تنال الأجر', 'img': 'widget_21.png'},
    {'title': 'وقت المساء', 'desc': 'وقت مثالي للمراجعة', 'img': 'widget_22.png'},
    {'title': 'شارك علمك - علِّم غيرك تكسب أجرين', 'desc': 'زكاة العلم نشره', 'img': 'widget_23.png'},
    {'title': 'اللهم علماً نافعاً ورزقاً طيباً', 'desc': 'ادع الله أن يبارك في علمك', 'img': 'widget_24.png'},

    // 12 AM - 6 AM
    {'title': 'تصبح على خير! غداً تحديات جديدة', 'desc': 'نم مبكراً لتستيقظ نشيطاً', 'img': 'widget_25.png'},
    {'title': 'Streak: حافظ على الشعلة!', 'desc': 'أنت تبلي بلاءً حسناً', 'img': 'widget_26.png'},
    {'title': 'المستوى 7 | 1,250 XP', 'desc': 'استمر في التقدم', 'img': 'widget_27.png'},
    {'title': 'تقدمك الأسبوعي بانتظارك', 'desc': 'أكمل مسارك التعليمي', 'img': 'widget_28.png'},
    {'title': 'Coins: تسوق في المتجر!', 'desc': 'استخدم عملاتك بحكمة', 'img': 'widget_29.png'},
    {'title': 'Code Master - سيد البرمجة', 'desc': 'أنت تبني مستقبلك', 'img': 'widget_30.png'},
  ];

  Future<void> updateWidget() async {
    if (kIsWeb) return;
    final now = DateTime.now();
    final hour = now.hour;
    
    Map<String, String> content;
    
    if (hour >= 6 && hour < 12) {
      content = _contents[Random().nextInt(6)];
    } else if (hour >= 12 && hour < 18) {
      content = _contents[6 + Random().nextInt(6)];
    } else if (hour >= 18 && hour < 24) {
      // دمج أوقات الصلاة/الروحانية مع المساء بشكل عشوائي
      if (Random().nextBool()) {
        content = _contents[12 + Random().nextInt(6)];
      } else {
        content = _contents[18 + Random().nextInt(6)];
      }
    } else {
      content = _contents[24 + Random().nextInt(6)];
    }

    await HomeWidget.saveWidgetData<String>('widget_title', content['title']);
    await HomeWidget.saveWidgetData<String>('widget_desc', content['desc']);
    await HomeWidget.saveWidgetData<String>('widget_img', content['img']);
    
    await HomeWidget.updateWidget(
      name: _androidWidgetName,
      androidName: _androidWidgetName,
      iOSName: 'CodeMasterWidget',
    );
  }

  void initializeWorkmanager() {
    if (kIsWeb) return;
    Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    Workmanager().registerPeriodicTask(
      'widget_update_task',
      'updateWidgetTask',
      frequency: const Duration(minutes: 60),
    );
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await WidgetService.instance.updateWidget();
    return Future.value(true);
  });
}


