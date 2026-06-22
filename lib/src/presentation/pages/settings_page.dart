import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/datasources/local/database_tables.dart';
import '../../data/repositories/course_repository.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';
import 'study_reminder_page.dart';
import '../../services/star_service.dart';
import '../../services/backup_service.dart';
import '../../services/cloud_backup_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _favoriteCourse;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _favoriteCourse = prefs.getString('favorite_course'));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;

        return Scaffold(
          appBar: AppBar(
            title: Text('settings'.tr()),
            centerTitle: true,
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
            ),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
              children: [
                _buildSectionTitle(context, 'appearance'.tr(), icon: Remix.palette_line),
                const SizedBox(height: 16),
                _buildSettingTile(
                  context,
                  'dark_mode'.tr(),
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: isDark,
                    onChanged: (v) {
                      context.read<SettingsBloc>().add(
                            ChangeThemeMode(v ? ThemeMode.dark : ThemeMode.light),
                          );
                    },
                  ),
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context,
                  'الوضع الليلي التلقائي (7 مساءً - 7 صباحاً)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.autoDarkMode,
                    onChanged: (v) {
                      context.read<SettingsBloc>().add(ToggleAutoDarkMode(v));
                    },
                  ),
                ).animate().fadeIn(delay: 150.ms),
                const SizedBox(height: 12),
                _buildFontSizeSlider(context, state.fontSize)
                    .animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 16),
                _buildSectionTitle(context, 'وضع القراءة', icon: Remix.book_2_line),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context,
                  'وضع القراءة (خط كبير، خلفية مريحة، تركيز تام)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.readingMode,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleReadingMode(v)),
                  ),
                ).animate().fadeIn(delay: 250.ms),

                const SizedBox(height: 16),
                _buildSectionTitle(context, 'وضع التركيز', icon: Remix.fullscreen_line),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context,
                  'وضع التركيز (إخفاء الشريط العلوي والسفلي للتركيز على المحتوى)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.focusMode,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleFocusMode(v)),
                  ),
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 16),
                _buildSectionTitle(context, 'اللون الرئيسي', icon: Remix.palette_line),
                const SizedBox(height: 12),
                _buildColorPicker(context, state.accentColorIndex)
                    .animate().fadeIn(delay: 300.ms),
                
                const SizedBox(height: 32), // Mission 1
                _buildSectionTitle(context, 'language'.tr(), icon: Remix.global_line),
                const SizedBox(height: 16),
                _buildLanguageSelector(context, state.locale)
                    .animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 12),
                _buildFavoriteCourseTile(context)
                    .animate().fadeIn(delay: 350.ms),

                const SizedBox(height: 32), // Mission 1
                _buildSectionTitle(context, 'notifications'.tr(), icon: Remix.notification_3_line),
                const SizedBox(height: 16),
                _buildSettingTile(
                  context,
                  'تذكير الدراسة اليومي (8 مساءً)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.notifyStudy,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleNotification('study', v)),
                  ),
                ).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context,
                  'تحديات اليوم (9 صباحاً)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.notifyChallenge,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleNotification('challenge', v)),
                  ),
                ).animate().fadeIn(delay: 500.ms),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context,
                  'حماية الـ Streak (10 مساءً)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.notifyStreak,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleNotification('streak', v)),
                  ),
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 32),
                _buildSectionTitle(context, 'dnd_mode'.tr(), icon: Remix.moon_line),
                const SizedBox(height: 16),
                _buildSettingTile(
                  context,
                  'تفعيل وضع عدم الإزعاج',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.dndEnabled,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleDnd(v)),
                  ),
                ).animate().fadeIn(delay: 650.ms),
                if (state.dndEnabled) ...[
                  const SizedBox(height: 12),
                  _buildDndHoursPicker(context, state),
                ],

                const SizedBox(height: 32),
                _buildSectionTitle(context, 'توفير البيانات', icon: Remix.battery_saver_line),
                const SizedBox(height: 16),
                _buildSettingTile(
                  context,
                  'وضع توفير البيانات (صور رمزية بدلاً من الصور)',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.dataSaverEnabled,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleDataSaver(v)),
                  ),
                ).animate().fadeIn(delay: 700.ms),

                const SizedBox(height: 32),
                _buildSectionTitle(context, 'الأمان والحماية', icon: Remix.shield_check_line),
                const SizedBox(height: 16),
                _buildSettingTile(
                  context,
                  'قفل التطبيق ببصمة الإصبع',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.appLockEnabled,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleAppLock(v)),
                  ),
                ).animate().fadeIn(delay: 600.ms),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context,
                  'تذكير مخصص للدراسة',
                  IconButton(
                    icon: const Icon(Remix.arrow_right_s_line, color: AppTheme.accentGold),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const StudyReminderPage()),
                    ),
                  ),
                ).animate().fadeIn(delay: 650.ms),
                
                const SizedBox(height: 32),
                _buildSectionTitle(context, 'إعدادات الصوت (TTS)', icon: Remix.volume_up_line),
                const SizedBox(height: 16),
                _buildSettingTile(
                  context,
                  'تفعيل قراءة الدروس صوتياً',
                  Switch(
                    activeColor: AppTheme.accentGold,
                    value: state.ttsEnabled,
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleTts(v)),
                  ),
                ).animate().fadeIn(delay: 700.ms),
                const SizedBox(height: 12),
                _buildTtsSlider(context, 'سرعة القراءة', state.ttsRate, 0.25, 1.0, (v) {
                  context.read<SettingsBloc>().add(UpdateTtsRate(v));
                }).animate().fadeIn(delay: 750.ms),
                const SizedBox(height: 12),
                _buildTtsSlider(context, 'مستوى الصوت', state.ttsVolume, 0.0, 1.0, (v) {
                  context.read<SettingsBloc>().add(UpdateTtsVolume(v));
                }).animate().fadeIn(delay: 800.ms),

                const SizedBox(height: 32),
                _buildSectionTitle(context, 'إدارة البيانات', icon: Remix.database_2_line),
                const SizedBox(height: 16),
                _buildManageButton(context, 'تصدير التقدم', Remix.upload_2_line, AppTheme.accentGold, () => _exportProgress(context)),
                const SizedBox(height: 12),
                _buildManageButton(context, 'استيراد التقدم', Remix.download_2_line, AppTheme.accentGold, () => _importProgress(context)),
                const SizedBox(height: 12),
                _buildManageButton(context, 'إعادة تعيين التقدم', Remix.refresh_line, AppTheme.errorRed, () => _resetProgress(context)),
                const SizedBox(height: 12),
                _buildManageButton(context, 'نسخ احتياطي آمن', Remix.shield_check_line, AppTheme.accentGreen, () => _createBackup(context)),
                const SizedBox(height: 12),
                _buildManageButton(context, 'استعادة من نسخة احتياطية', Remix.history_line, AppTheme.accentBlue, () => _restoreBackup(context)),
                const SizedBox(height: 12),
                _buildManageButton(context, 'نسخ احتياطي سحابي', Remix.cloud_line, AppTheme.accentGold, () => _cloudBackup(context)),
                const SizedBox(height: 12),
                _buildManageButton(context, 'استعادة سحابية', Remix.cloud_off_line, AppTheme.accentBlue, () => _cloudRestore(context)),
                
                const SizedBox(height: 32),
                _buildSectionTitle(context, 'سجل النجوم', icon: Remix.star_line),
                const SizedBox(height: 16),
                _buildStarHistory(context),

                const SizedBox(height: 32),
                _buildSectionTitle(context, 'الحساب', icon: Remix.user_3_line),
                const SizedBox(height: 16),
                _buildManageButton(context, 'حذف الحساب وجميع البيانات', Remix.delete_bin_7_line, AppTheme.errorRed, () => _deleteAccount(context)),
                
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStarHistory(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: StarService.instance.getHistory(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Remix.star_line, color: AppTheme.accentGold.withValues(alpha: 0.5), size: 20),
                const SizedBox(width: 8),
                Text('لا توجد معاملات نجوم بعد', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13)),
              ],
            ),
          );
        }
        return GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: snapshot.data!.map((tx) {
              final type = tx['type'] as String;
              final amount = tx['amount'] as int;
              final reason = tx['reason'] as String? ?? '';
              final date = tx['created_at'] as String? ?? '';
              final isEarn = type == 'earn';
              return ListTile(
                dense: true,
                leading: Icon(isEarn ? Remix.star_fill : Remix.star_line, color: isEarn ? AppTheme.accentGold : Colors.redAccent, size: 18),
                title: Text(reason.isEmpty ? (isEarn ? 'ربح نجوم' : 'إنفاق نجوم') : reason, style: const TextStyle(fontSize: 13, color: Colors.white)),
                trailing: Text(
                  '${isEarn ? '+' : '-'}$amount ⭐',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isEarn ? AppTheme.accentGold : Colors.redAccent,
                  ),
                ),
                subtitle: date.isNotEmpty ? Text(date.substring(0, 10), style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11)) : null,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppTheme.accentGold, size: 24),
          const SizedBox(width: 12),
        ],
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.accentGold)),
      ],
    );
  }

  Widget _buildSettingTile(BuildContext context, String title, Widget trailing) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        trailing: trailing,
      ),
    );
  }

  Widget _buildFontSizeSlider(BuildContext context, double currentSize) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('font_size'.tr(), style: Theme.of(context).textTheme.titleMedium),
              Text(currentSize.toInt().toString(), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.accentGold,
              inactiveTrackColor: Colors.white10,
              thumbColor: AppTheme.accentGold,
              overlayColor: AppTheme.accentGold.withValues(alpha: 0.1),
            ),
            child: Slider(
              value: currentSize,
              min: 12,
              max: 18,
              divisions: 3,
              onChanged: (v) {
                context.read<SettingsBloc>().add(ChangeFontSize(v));
              },
            ),
          ),
        ],
      ),
    );
  }

  static const List<Color> _accentColors = [
    AppTheme.accentGold,
    AppTheme.accentBlue,
    AppTheme.accentGreen,
    AppTheme.accentPurple,
    AppTheme.accentRed,
    AppTheme.accentOrange,
  ];

  static const List<String> _accentNames = ['ذهبي', 'أزرق', 'أخضر', 'بنفسجي', 'أحمر', 'برتقالي'];

  Widget _buildColorPicker(BuildContext context, int currentIndex) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: List.generate(_accentColors.length, (i) {
          final isSelected = currentIndex == i;
          return GestureDetector(
            onTap: () => context.read<SettingsBloc>().add(ChangeAccentColor(i)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56,
              height: 72,
              decoration: BoxDecoration(
                color: _accentColors[i],
                borderRadius: BorderRadius.circular(16),
                border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                boxShadow: isSelected ? [BoxShadow(color: _accentColors[i].withValues(alpha: 0.5), blurRadius: 8)] : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isSelected)
                    const Icon(Remix.check_line, color: Colors.white, size: 20),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _accentNames[i],
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context, Locale currentLocale) {
    final languages = [
      {'code': 'ar', 'name': 'arabic'.tr(), 'flag': '🇸🇦'},
      {'code': 'en', 'name': 'english'.tr(), 'flag': '🇺🇸'},
      {'code': 'fr', 'name': 'french'.tr(), 'flag': '🇫🇷'},
    ];

    return GlassCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: languages.map((lang) {
          bool isSelected = currentLocale.languageCode == lang['code'];
          return Column(
            children: [
              ListTile(
                onTap: () {
                  context.read<SettingsBloc>().add(ChangeLanguage(Locale(lang['code']!)));
                },
                leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
                title: Text(lang['name']!, style: Theme.of(context).textTheme.titleMedium),
                trailing: isSelected 
                    ? const Icon(Remix.checkbox_circle_fill, color: AppTheme.accentGold, size: 28) 
                    : const Icon(Remix.checkbox_blank_circle_line, color: Colors.white10, size: 28),
              ),
              if (lang != languages.last) Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDndHoursPicker(BuildContext context, SettingsState state) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Remix.time_line, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 12),
              Text('from'.tr(), style: Theme.of(context).textTheme.bodyMedium),
              const Spacer(),
              GestureDetector(
                onTap: () => _pickHour(context, state.dndStartHour, false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.dndStartHour.toString().padLeft(2, '0')}:00',
                    style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Remix.time_line, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 12),
              Text('to'.tr(), style: Theme.of(context).textTheme.bodyMedium),
              const Spacer(),
              GestureDetector(
                onTap: () => _pickHour(context, state.dndEndHour, true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.dndEndHour.toString().padLeft(2, '0')}:00',
                    style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('dnd_description'.tr(), style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
        ],
      ),
    );
  }

  Future<void> _pickHour(BuildContext context, int currentHour, bool isEnd) async {
    final bloc = context.read<SettingsBloc>();
    final state = bloc.state;
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.accentGold),
          ),
          child: child!,
        );
      },
    );
    if (result != null && context.mounted) {
      if (isEnd) {
        bloc.add(UpdateDndHours(startHour: state.dndStartHour, endHour: result.hour));
      } else {
        bloc.add(UpdateDndHours(startHour: result.hour, endHour: state.dndEndHour));
      }
    }
  }

  Widget _buildFavoriteCourseTile(BuildContext context) {
    return GlassCard(
      onTap: () => _showFavoriteCoursePicker(context),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Remix.star_fill, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 12),
              Text('المسار المفضل', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _favoriteCourse?.replaceAll('_course', '').replaceAll('_', ' ').toUpperCase() ?? 'اختيار',
                style: const TextStyle(color: AppTheme.accentGold, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Remix.arrow_right_s_line, color: AppTheme.accentGold, size: 22),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showFavoriteCoursePicker(BuildContext context) async {
    final repo = CourseRepository();
    final courses = await repo.getActiveCourses();

    if (!mounted) return;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        title: const Text('اختر مسارك المفضل', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.separated(
            itemCount: courses.length,
            separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
            itemBuilder: (ctx, i) {
              final course = courses[i];
              final isSelected = course.id == _favoriteCourse;
              return ListTile(
                onTap: () => Navigator.pop(ctx, course.id),
                title: Text(course.title, style: TextStyle(color: isSelected ? AppTheme.accentGold : Colors.white70)),
                trailing: isSelected ? const Icon(Remix.checkbox_circle_fill, color: AppTheme.accentGold) : null,
              );
            },
          ),
        ),
      ),
    );

    if (result != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('favorite_course', result);
      setState(() => _favoriteCourse = result);
    }
  }

  Widget _buildManageButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return GlassCard(
      onTap: onTap,
      borderColor: color.withValues(alpha: 0.2),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.bold)),
          Icon(icon, color: color, size: 22),
        ],
      ),
    );
  }

  Future<void> _exportProgress(BuildContext context) async {
    try {
      final db = await DatabaseHelper.instance.database;
      if (db == null) return;

      final userMaps = await db.query('users', where: 'id = ?', whereArgs: ['default_user']);
      final progressMaps = await db.query('progress');
      final achievementMaps = await db.query('achievements');
      final lessonMaps = await db.query('lessons', where: 'is_completed = 1');

      final data = {
        'exported_at': DateTime.now().toIso8601String(),
        'app': 'Code Master',
        'user': userMaps.isNotEmpty ? userMaps.first : {},
        'progress': progressMaps,
        'achievements': achievementMaps,
        'completed_lessons': lessonMaps.isNotEmpty ? lessonMaps.map((m) => m['id']).toList() : [],
        'xp': userMaps.isNotEmpty ? userMaps.first['xp'] : 0,
        'level': userMaps.isNotEmpty ? userMaps.first['level'] : 1,
        'coins': userMaps.isNotEmpty ? userMaps.first['coins'] : 0,
      };

      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);

      final dir = await getTemporaryDirectory();
      final fileName = 'codemaster_progress_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(jsonStr);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ ملف التقدم، جارٍ فتح نافذة المشاركة...'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path)],
            text: 'تصدير التقدم - Code Master',
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل التصدير: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _importProgress(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        title: const Text('استيراد التقدم', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الصق بيانات JSON التي قمت بتصديرها سابقاً:', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 6,
              style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
              decoration: InputDecoration(
                hintText: '{ "exported_at": "..." }',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
            child: const Text('استيراد'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) return;

    try {
      final data = jsonDecode(result) as Map<String, dynamic>;
      final userData = data['user'] as Map<String, dynamic>?;
      if (userData == null) throw Exception('بيانات غير صالحة');

      final db = await DatabaseHelper.instance.database;
      if (db == null) return;

      await db.update(
        'users',
        {'xp': userData['xp'] ?? 0, 'level': userData['level'] ?? 1, 'coins': userData['coins'] ?? 0, 'streak': userData['streak'] ?? 0},
        where: 'id = ?',
        whereArgs: ['default_user'],
      );

      final achievements = data['achievements'] as List<dynamic>?;
      if (achievements != null) {
        for (final a in achievements) {
          final aMap = a as Map<String, dynamic>;
          await db.update(
            'achievements',
            {'is_unlocked': aMap['is_unlocked'] ?? 0, 'progress': aMap['progress'] ?? 0.0, 'unlocked_at': aMap['unlocked_at'] ?? ''},
            where: 'id = ?',
            whereArgs: [aMap['id']],
          );
        }
      }

      final completedLessons = data['completed_lessons'] as List<dynamic>?;
      if (completedLessons != null) {
        for (final lessonId in completedLessons) {
          await db.update('lessons', {'is_completed': 1}, where: 'id = ?', whereArgs: [lessonId.toString()]);
        }
      }

      final progressList = data['progress'] as List<dynamic>?;
      if (progressList != null) {
        for (final p in progressList) {
          final pMap = p as Map<String, dynamic>;
          await db.update(
            'progress',
            {
              'lessons_completed': pMap['lessons_completed'] ?? 0,
              'exercises_solved': pMap['exercises_solved'] ?? 0,
              'progress_percent': pMap['progress_percent'] ?? 0.0,
            },
            where: 'id = ?',
            whereArgs: [pMap['id']],
          );
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم استيراد التقدم بنجاح!'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الاستيراد: تأكد من صحة البيانات'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _resetProgress(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        title: const Row(
          children: [
            Icon(Remix.error_warning_line, color: AppTheme.errorRed, size: 28),
            SizedBox(width: 12),
            Text('تأكيد إعادة التعيين', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'سيتم حذف جميع بيانات التقدم: XP، المستوى، العملات، الدروس المكتملة، والجوائز. لا يمكن التراجع عن هذا الإجراء.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed, foregroundColor: Colors.white),
            child: const Text('نعم، إعادة تعيين'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final db = await DatabaseHelper.instance.database;
      if (db == null) return;

      await db.update('users', {'xp': 0, 'level': 1, 'coins': 0, 'streak': 0}, where: 'id = ?', whereArgs: ['default_user']);
      await db.update('progress', {'lessons_completed': 0, 'exercises_solved': 0, 'progress_percent': 0.0}, where: '1 = 1');
      await db.update('achievements', {'is_unlocked': 0, 'progress': 0.0, 'unlocked_at': ''}, where: '1 = 1');
      await db.update('lessons', {'is_completed': 0}, where: '1 = 1');

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إعادة تعيين التقدم بنجاح!'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل إعادة التعيين: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _createBackup(BuildContext context) async {
    try {
      final path = await BackupService.instance.createBackup();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم إنشاء النسخة الاحتياطية بنجاح: $path'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل إنشاء النسخة الاحتياطية: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    try {
      final backups = await BackupService.instance.listBackups();
      if (backups.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا توجد نسخ احتياطية متاحة'),
              backgroundColor: AppTheme.warningOrange,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final backup = backups.first;
      final success = await BackupService.instance.restoreFromBackup(backup['path']);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'تمت استعادة البيانات بنجاح' : 'فشل استعادة البيانات'),
            backgroundColor: success ? AppTheme.successGreen : AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل استعادة النسخة الاحتياطية: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Future<void> _cloudBackup(BuildContext context) async {
    try {
      final success = await CloudBackupService.instance.backupToCloud();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '✅ تم النسخ الاحتياطي السحابي بنجاح' : '❌ فشل النسخ الاحتياطي السحابي'),
            backgroundColor: success ? AppTheme.successGreen : AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل النسخ الاحتياطي: $e'), backgroundColor: AppTheme.errorRed, behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _cloudRestore(BuildContext context) async {
    try {
      final hasBackup = await CloudBackupService.instance.hasCloudBackup();
      if (!hasBackup) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('لا توجد نسخة احتياطية سحابية متاحة'), backgroundColor: AppTheme.warningOrange, behavior: SnackBarBehavior.floating),
          );
        }
        return;
      }

      final backupData = await CloudBackupService.instance.restoreFromCloud();
      if (backupData == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشل قراءة بيانات النسخة الاحتياطية'), backgroundColor: AppTheme.errorRed, behavior: SnackBarBehavior.floating),
          );
        }
        return;
      }

      final success = await CloudBackupService.instance.applyBackupData(backupData);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? '✅ تمت استعادة البيانات السحابية بنجاح' : '❌ فشل استعادة البيانات'),
            backgroundColor: success ? AppTheme.successGreen : AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الاستعادة السحابية: $e'), backgroundColor: AppTheme.errorRed, behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: const Row(
          children: [
            Icon(Remix.error_warning_line, color: AppTheme.errorRed, size: 28),
            SizedBox(width: 12),
            Text('حذف الحساب', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'سيتم حذف جميع بياناتك بشكل دائم: XP، المستوى، العملات، الدروس، الجوائز، الشهادات، وكل التقدم. لا يمكن التراجع عن هذا الإجراء.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed, foregroundColor: Colors.white),
            child: const Text('تأكيد الحذف النهائي'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final db = await DatabaseHelper.instance.database;
      if (db == null) return;

      for (final table in DatabaseTables.tableNames) {
        await db.delete(table);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حذف الحساب وجميع البيانات بنجاح.'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل حذف البيانات: $e'), backgroundColor: AppTheme.errorRed),
        );
      }
    }
  }

  Widget _buildTtsSlider(BuildContext context, String label, double value, double min, double max, Function(double) onChanged) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleMedium),
              Text(value.toStringAsFixed(2), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.accentGold,
              inactiveTrackColor: Colors.white10,
              thumbColor: AppTheme.accentGold,
              overlayColor: AppTheme.accentGold.withValues(alpha: 0.1),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
