import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/routes.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  factory NotificationService() => instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        _handleNotificationTap(details);
      },
    );

    // طلب صلاحيات الأندرويد 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // إرسال إشعار فوري (مثل الإنجازات)
  Future<void> showAchievement(String title, String description) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'achievement_channel',
      'إنجازات Code Master',
      channelDescription: 'إشعارات عند فتح إنجازات جديدة',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFFFFD700), // ذهبي
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      description,
      details,
    );
  }

  // إشعار دراسة سريع
  Future<void> showInstantAlert(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'quick_alerts',
      'تنبيهات سريعة',
      importance: Importance.high,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(0, title, body, details);
  }

  Future<void> showSecurityNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'security_channel',
      'التنبيهات الأمنية',
      channelDescription: 'تنبيهات أمنية مهمة',
      importance: Importance.high,
      priority: Priority.max,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(DateTime.now().millisecond, title, body, details);
  }

  Future<void> showBackupNotification(bool success) async {
    if (success) {
      await showSecurityNotification(
        'تم النسخ الاحتياطي بنجاح',
        'تم حفظ نسخة احتياطية من بياناتك وتقدمك بشكل آمن.',
      );
    } else {
      await showSecurityNotification(
        'فشل النسخ الاحتياطي',
        'تعذر إنشاء نسخة احتياطية. يرجى التحقق من مساحة التخزين.',
      );
    }
  }

  // جدولة كافة الإشعارات بناءً على الإعدادات
  Future<void> scheduleAll() async {
    await cancelAll();
    final prefs = await SharedPreferences.getInstance();

    // إشعارات الدراسة (8 مساءً)
    if (prefs.getBool('notify_study') ?? true) {
      await _scheduleDaily(
        id: 1,
        title: 'حان وقت الدراسة! 📚',
        body: 'لا تكسر سلسلة تقدمك! 5 دقائق فقط تكفي لإحراز فرق.',
        hour: 20,
      );
    }

    // تحدي اليوم (9 صباحاً)
    if (prefs.getBool('notify_challenge') ?? true) {
      await _scheduleDaily(
        id: 2,
        title: '⚔️ تحدي اليوم في انتظارك!',
        body: 'ادخل الآن وواجه تحدي اليوم لتكسب XP مضاعف!',
        hour: 9,
      );
    }

    // تحذير الـ Streak (10 مساءً)
    if (prefs.getBool('notify_streak') ?? true) {
      await _scheduleDaily(
        id: 3,
        title: '🔥 سلسلة تقدمك في خطر!',
        body: 'آخر فرصة اليوم للدراسة وحماية الـ Streak الخاص بك.',
        hour: 22,
      );
    }
  }

  Future<void> _scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
  }) async {
    if (await _isInDndHours(hour)) return;
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'code_master_daily',
          'Code Master Daily',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<bool> _isInDndHours(int notificationHour) async {
    final prefs = await SharedPreferences.getInstance();
    final dndEnabled = prefs.getBool('dnd_enabled') ?? false;
    if (!dndEnabled) return false;
    final startHour = prefs.getInt('dnd_start_hour') ?? 22;
    final endHour = prefs.getInt('dnd_end_hour') ?? 8;
    if (startHour > endHour) {
      return notificationHour >= startHour || notificationHour < endHour;
    }
    return notificationHour >= startHour && notificationHour < endHour;
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }

  Future<void> scheduleStudyReminder(int hour, int minute) async {
    await _notificationsPlugin.cancel(100); // استخدام ID 100 للتذكير المخصص
    await _notificationsPlugin.zonedSchedule(
      100,
      'حان وقت الدراسة! 📚',
      '5 دقائق فقط تكفي لحماية سلسلتك وإحراز تقدم جديد 🔥',
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'study_reminder',
          'Study Reminder',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelStudyReminder() async {
    await _notificationsPlugin.cancel(100);
  }

  void _handleNotificationTap(NotificationResponse details) {
    AppRouter.router.go('/learn');
  }

  Future<void> scheduleReviewNotification(String lessonTitle, DateTime reviewDate, int reviewId) async {
    final now = tz.TZDateTime.now(tz.local);
    final scheduled = tz.TZDateTime.from(reviewDate, tz.local);

    if (scheduled.isBefore(now)) return;

    await _notificationsPlugin.zonedSchedule(
      reviewId,
      'مراجعة درس: $lessonTitle',
      'حان وقت مراجعة درس "$lessonTitle" لتعزيز ما تعلمته!',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'review_channel',
          'مراجعات الدروس',
          channelDescription: 'إشعارات مراجعة الدروس في الموعد المحدد',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
