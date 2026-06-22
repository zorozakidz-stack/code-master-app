import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_event.dart';
import 'settings_state.dart';

import 'package:code_master/src/services/notification_service.dart';
import 'package:code_master/src/services/tts_service.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<ChangeThemeMode>(_onChangeThemeMode);
    on<ChangeLanguage>(_onChangeLanguage);
    on<ChangeFontSize>(_onChangeFontSize);
    on<ToggleNotification>(_onToggleNotification);
    on<ToggleAppLock>(_onToggleAppLock);
    on<ToggleTts>(_onToggleTts);
    on<UpdateTtsRate>(_onUpdateTtsRate);
    on<UpdateTtsVolume>(_onUpdateTtsVolume);
    on<ToggleDnd>(_onToggleDnd);
    on<UpdateDndHours>(_onUpdateDndHours);
    on<ToggleAutoDarkMode>(_onToggleAutoDarkMode);
    on<ToggleDataSaver>(_onToggleDataSaver);
    on<ToggleReadingMode>(_onToggleReadingMode);
    on<ToggleFocusMode>(_onToggleFocusMode);
    on<ChangeAccentColor>(_onChangeAccentColor);
    
    add(const LoadSettings());
  }

  Future<void> _onLoadSettings(LoadSettings event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeStr = prefs.getString('theme_mode') ?? 'dark';
    final langCode = prefs.getString('language_code') ?? 'ar';
    final fontSize = prefs.getDouble('font_size') ?? 14.0;
    final notifyStudy = prefs.getBool('notify_study') ?? true;
    final notifyStreak = prefs.getBool('notify_streak') ?? true;
    final notifyChallenge = prefs.getBool('notify_challenge') ?? true;
    final appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
    final ttsEnabled = prefs.getBool('tts_enabled') ?? true;
    final ttsRate = prefs.getDouble('tts_rate') ?? 0.5;
    final ttsVolume = prefs.getDouble('tts_volume') ?? 0.8;
    final dndEnabled = prefs.getBool('dnd_enabled') ?? false;
    final dndStartHour = prefs.getInt('dnd_start_hour') ?? 22;
    final dndEndHour = prefs.getInt('dnd_end_hour') ?? 8;
    final dataSaverEnabled = prefs.getBool('data_saver_enabled') ?? false;
    final autoDarkMode = prefs.getBool('auto_dark_mode') ?? false;
    final readingMode = prefs.getBool('reading_mode') ?? false;
    final focusMode = prefs.getBool('focus_mode') ?? false;
    final accentColorIndex = prefs.getInt('accent_color_index') ?? 0;

    ThemeMode mode = ThemeMode.dark;
    if (themeStr == 'light') mode = ThemeMode.light;
    if (themeStr == 'system') mode = ThemeMode.system;

    // Apply TTS settings to service
    final tts = TtsService.instance;
    await tts.setSpeechRate(ttsRate);
    await tts.setVolume(ttsVolume);

    emit(state.copyWith(
      themeMode: mode,
      locale: Locale(langCode),
      fontSize: fontSize,
      notifyStudy: notifyStudy,
      notifyStreak: notifyStreak,
      notifyChallenge: notifyChallenge,
      appLockEnabled: appLockEnabled,
      ttsEnabled: ttsEnabled,
      ttsRate: ttsRate,
      ttsVolume: ttsVolume,
      dndEnabled: dndEnabled,
      dndStartHour: dndStartHour,
      dndEndHour: dndEndHour,
      dataSaverEnabled: dataSaverEnabled,
      autoDarkMode: autoDarkMode,
      readingMode: readingMode,
      focusMode: focusMode,
      accentColorIndex: accentColorIndex,
    ));
  }

  Future<void> _onToggleTts(ToggleTts event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tts_enabled', event.value);
    emit(state.copyWith(ttsEnabled: event.value));
  }

  Future<void> _onUpdateTtsRate(UpdateTtsRate event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_rate', event.rate);
    await TtsService.instance.setSpeechRate(event.rate);
    emit(state.copyWith(ttsRate: event.rate));
  }

  Future<void> _onUpdateTtsVolume(UpdateTtsVolume event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_volume', event.volume);
    await TtsService.instance.setVolume(event.volume);
    emit(state.copyWith(ttsVolume: event.volume));
  }

  Future<void> _onToggleAppLock(ToggleAppLock event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_lock_enabled', event.value);
    emit(state.copyWith(appLockEnabled: event.value));
  }

  Future<void> _onToggleNotification(ToggleNotification event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify_${event.type}', event.value);
    
    if (event.type == 'study') emit(state.copyWith(notifyStudy: event.value));
    if (event.type == 'streak') emit(state.copyWith(notifyStreak: event.value));
    if (event.type == 'challenge') emit(state.copyWith(notifyChallenge: event.value));

    // إعادة جدولة الإشعارات بناءً على التغييرات
    await NotificationService.instance.scheduleAll();
  }

  Future<void> _onChangeThemeMode(ChangeThemeMode event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    String modeStr = 'dark';
    if (event.themeMode == ThemeMode.light) modeStr = 'light';
    if (event.themeMode == ThemeMode.system) modeStr = 'system';
    
    await prefs.setString('theme_mode', modeStr);
    emit(state.copyWith(themeMode: event.themeMode));
  }

  Future<void> _onChangeLanguage(ChangeLanguage event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', event.locale.languageCode);
    emit(state.copyWith(locale: event.locale));
  }

  Future<void> _onChangeFontSize(ChangeFontSize event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', event.fontSize);
    emit(state.copyWith(fontSize: event.fontSize));
  }

  Future<void> _onToggleDnd(ToggleDnd event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_enabled', event.value);
    emit(state.copyWith(dndEnabled: event.value));
  }

  Future<void> _onUpdateDndHours(UpdateDndHours event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dnd_start_hour', event.startHour);
    await prefs.setInt('dnd_end_hour', event.endHour);
    emit(state.copyWith(dndStartHour: event.startHour, dndEndHour: event.endHour));
  }

  Future<void> _onToggleDataSaver(ToggleDataSaver event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('data_saver_enabled', event.value);
    emit(state.copyWith(dataSaverEnabled: event.value));
  }

  Future<void> _onToggleAutoDarkMode(ToggleAutoDarkMode event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_dark_mode', event.value);
    emit(state.copyWith(autoDarkMode: event.value));
  }

  Future<void> _onToggleReadingMode(ToggleReadingMode event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reading_mode', event.value);
    emit(state.copyWith(readingMode: event.value));
  }

  Future<void> _onToggleFocusMode(ToggleFocusMode event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('focus_mode', event.value);
    emit(state.copyWith(focusMode: event.value));
  }

  Future<void> _onChangeAccentColor(ChangeAccentColor event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('accent_color_index', event.index);
    emit(state.copyWith(accentColorIndex: event.index));
  }
}
