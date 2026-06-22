class MentorService {
  MentorService._();
  static final MentorService instance = MentorService._();

  String getMessage(int completedLessons, int streak) {
    final messages = <String>[
      if (completedLessons >= 100) '🌟 مذهل! 100 درس مكتمل! أنت قدوة للجميع!',
      if (completedLessons >= 50) '🚀 أنت قريب جداً من النهاية! واصل التحدي!',
      if (completedLessons >= 25) '💪 نصف الطريق! أنت رائع! استمر بنفس القوة!',
      if (completedLessons >= 10) '🎯 أنت في الطريق الصحيح! 10 دروس مكتملة!',
      if (completedLessons >= 5) '🔥 5 دروس مكتملة! بداية قوية!',
      if (completedLessons >= 1) '📚 رحلة عظيمة تبدأ بخطوة! استمر!',
      if (streak >= 30) '💎 شهر كامل من التعلم! أنت أسطورة حقيقية!',
      if (streak >= 14) '🔥 أسبوعان متتاليان! التزامك يثير الإعجاب!',
      if (streak >= 7) '🔥 7 أيام متتالية! أنت ملتزم جداً!',
      if (streak >= 3) '⚡ 3 أيام متتالية! استمرارية ممتازة!',
      if (completedLessons == 0 && streak == 0) '🚀 ابدأ رحلتك التعليمية الآن! أول درس ينتظرك!',
    ];

    if (messages.isEmpty) {
      return '🚀 استمر في التعلم! كل يوم هو فرصة جديدة!';
    }

    return messages[DateTime.now().millisecondsSinceEpoch % messages.length];
  }
}
