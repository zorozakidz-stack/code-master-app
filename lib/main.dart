import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'src/config/routes.dart';
import 'src/config/theme.dart';
import 'src/presentation/bloc/settings/settings_bloc.dart';
import 'src/presentation/bloc/settings/settings_state.dart';
import 'src/presentation/bloc/auth/auth_bloc.dart';
import 'src/presentation/bloc/auth/auth_event.dart';
import 'src/data/datasources/local/database_helper.dart';
import 'src/services/notification_service.dart';
import 'src/services/widget_service.dart';
import 'src/services/streak_service.dart';
import 'src/config/dependencies.dart';

import 'package:remixicon/remixicon.dart';
import 'src/services/firebase_service.dart';
import 'src/services/tts_service.dart';
import 'src/services/app_lock_service.dart';
import 'src/services/backup_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  
  // تهيئة TTS
  try {
    await TtsService.instance.init();
  } catch (e) {
    debugPrint('TTS Initialization Error: $e');
  }
  // تهيئة Firebase بأمان لتفادي الشاشة البيضاء في حالة غياب الإعدادات أو الإنترنت
  try {
    await FirebaseService.initializeFirebase();
  } catch (e) {
    debugPrint('Firebase Initialization Error: $e');
  }
  
  // تهيئة الخدمات بشكل متزامن قبل التشغيل لضمان استقرار البيانات
  try {
    await NotificationService.instance.initialize();
  } catch (e) {
    debugPrint('Notification Service Initialization Error: $e');
  }

  try {
    await DatabaseHelper.instance.database;
  } catch (e) {
    debugPrint('Database Initialization Error: $e');
  }

  try {
    await DependencyInjection.init();
  } catch (e) {
    debugPrint('Dependency Injection Initialization Error: $e');
  }
  
  // تهيئة الخدمات في الخلفية بأمان
  try {
    NotificationService.instance.scheduleAll();
  } catch (e) {
    debugPrint('Notification Scheduling Error: $e');
  }

  try {
    StreakService.instance.checkAndUpdateStreak();
  } catch (e) {
    debugPrint('Streak Service Error: $e');
  }

  try {
    FirebaseService.instance.syncContent();
  } catch (e) {
    debugPrint('Firebase Sync Error: $e');
  }

  try {
    WidgetService.instance.updateWidget();
    WidgetService.instance.initializeWorkmanager();
  } catch (e) {
    debugPrint('Widget/Workmanager Initialization Error: $e');
  }

  try {
    BackupService.instance.createBackup();
  } catch (e) {
    debugPrint('Auto Backup Error: $e');
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => SettingsBloc()),
          BlocProvider(create: (context) => AuthBloc()..add(CheckLoginStatus())),
        ],
        child: const CodeMasterApp(),
      ),
    ),
  );
}

class CodeMasterApp extends StatefulWidget {
  const CodeMasterApp({super.key});

  @override
  State<CodeMasterApp> createState() => _CodeMasterAppState();
}

class _CodeMasterAppState extends State<CodeMasterApp> {
  bool _unlocked = false;
  bool _biometricChecked = false;

  Future<void> _checkBiometric(BuildContext context, SettingsState state) async {
    if (_biometricChecked) return;
    _biometricChecked = true;

    if (state.appLockEnabled) {
      final available = await AppLockService.instance.isBiometricAvailable();
      if (available && mounted) {
        final ok = await AppLockService.instance.authenticate();
        if (mounted) setState(() => _unlocked = ok);
        return;
      }
    }
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _unlocked = true);
      });
    }
  }

  ThemeMode _effectiveThemeMode(SettingsState state) {
    if (!state.autoDarkMode) return state.themeMode;
    final hour = DateTime.now().hour;
    if (hour >= 19 || hour < 7) return ThemeMode.dark;
    return ThemeMode.light;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (context.locale != state.locale) {
          context.setLocale(state.locale);
        }

        final app = MaterialApp.router(
          title: 'Code Master',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(fontSize: state.fontSize, accentIndex: state.accentColorIndex, readingMode: state.readingMode),
          darkTheme: AppTheme.darkTheme(fontSize: state.fontSize, accentIndex: state.accentColorIndex, readingMode: state.readingMode),
          themeMode: _effectiveThemeMode(state),
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: state.locale,
          routerConfig: AppRouter.router,
        );

        if (!_biometricChecked) {
          _checkBiometric(context, state);
          return Directionality(
            textDirection: ui.TextDirection.rtl,
            child: Material(
              color: const Color(0xFF0D0D1A),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppTheme.accentGold),
                    const SizedBox(height: 24),
                    Text(
                      'Code Master',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'يتم التحقق من الأمان...',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!_unlocked) {
          return Directionality(
            textDirection: ui.TextDirection.rtl,
            child: Material(
              color: const Color(0xFF0D0D1A),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Remix.shield_keyhole_line, size: 80, color: AppTheme.accentGold.withValues(alpha: 0.6)),
                    const SizedBox(height: 24),
                    Text('Code Master', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('المس البصمة لفتح التطبيق', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white54)),
                    const SizedBox(height: 32),
                    TextButton.icon(
                      onPressed: () => setState(() => _unlocked = true),
                      icon: const Icon(Remix.lock_unlock_line, color: Colors.white54),
                      label: const Text('تخطي', style: TextStyle(color: Colors.white54)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return app;
      },
    );
  }
}
