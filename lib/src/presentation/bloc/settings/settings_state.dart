import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;
  final double fontSize;
  final bool notifyStudy;
  final bool notifyStreak;
  final bool notifyChallenge;
  final bool appLockEnabled;
  final bool ttsEnabled;
  final double ttsRate;
  final double ttsVolume;
  final bool dndEnabled;
  final int dndStartHour;
  final int dndEndHour;
  final bool dataSaverEnabled;
  final bool autoDarkMode;
  final bool readingMode;
  final bool focusMode;
  final int accentColorIndex;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.fontSize = 14.0,
    this.notifyStudy = true,
    this.notifyStreak = true,
    this.notifyChallenge = true,
    this.appLockEnabled = false,
    this.ttsEnabled = true,
    this.ttsRate = 0.5,
    this.ttsVolume = 0.8,
    this.dndEnabled = false,
    this.dndStartHour = 22,
    this.dndEndHour = 8,
    this.dataSaverEnabled = false,
    this.autoDarkMode = false,
    this.readingMode = false,
    this.focusMode = false,
    this.accentColorIndex = 0,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    double? fontSize,
    bool? notifyStudy,
    bool? notifyStreak,
    bool? notifyChallenge,
    bool? appLockEnabled,
    bool? ttsEnabled,
    double? ttsRate,
    double? ttsVolume,
    bool? dndEnabled,
    int? dndStartHour,
    int? dndEndHour,
    bool? dataSaverEnabled,
    bool? autoDarkMode,
    bool? readingMode,
    bool? focusMode,
    int? accentColorIndex,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      fontSize: fontSize ?? this.fontSize,
      notifyStudy: notifyStudy ?? this.notifyStudy,
      notifyStreak: notifyStreak ?? this.notifyStreak,
      notifyChallenge: notifyChallenge ?? this.notifyChallenge,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      ttsRate: ttsRate ?? this.ttsRate,
      ttsVolume: ttsVolume ?? this.ttsVolume,
      dndEnabled: dndEnabled ?? this.dndEnabled,
      dndStartHour: dndStartHour ?? this.dndStartHour,
      dndEndHour: dndEndHour ?? this.dndEndHour,
      dataSaverEnabled: dataSaverEnabled ?? this.dataSaverEnabled,
      autoDarkMode: autoDarkMode ?? this.autoDarkMode,
      readingMode: readingMode ?? this.readingMode,
      focusMode: focusMode ?? this.focusMode,
      accentColorIndex: accentColorIndex ?? this.accentColorIndex,
    );
  }

  @override
  List<Object> get props => [
        themeMode,
        locale,
        fontSize,
        notifyStudy,
        notifyStreak,
        notifyChallenge,
        appLockEnabled,
        ttsEnabled,
        ttsRate,
        ttsVolume,
        dndEnabled,
        dndStartHour,
        dndEndHour,
        dataSaverEnabled,
        autoDarkMode,
        readingMode,
        focusMode,
        accentColorIndex,
      ];
}
