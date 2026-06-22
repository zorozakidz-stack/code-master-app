import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

class ChangeThemeMode extends SettingsEvent {
  final ThemeMode themeMode;
  const ChangeThemeMode(this.themeMode);

  @override
  List<Object> get props => [themeMode];
}

class ChangeLanguage extends SettingsEvent {
  final Locale locale;
  const ChangeLanguage(this.locale);

  @override
  List<Object> get props => [locale];
}

class ChangeFontSize extends SettingsEvent {
  final double fontSize;
  const ChangeFontSize(this.fontSize);

  @override
  List<Object> get props => [fontSize];
}

class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

class ToggleNotification extends SettingsEvent {
  final String type; // 'study', 'streak', 'challenge'
  final bool value;
  const ToggleNotification(this.type, this.value);

  @override
  List<Object> get props => [type, value];
}

class ToggleAppLock extends SettingsEvent {
  final bool value;
  const ToggleAppLock(this.value);

  @override
  List<Object> get props => [value];
}

class ToggleTts extends SettingsEvent {
  final bool value;
  const ToggleTts(this.value);

  @override
  List<Object> get props => [value];
}

class UpdateTtsRate extends SettingsEvent {
  final double rate;
  const UpdateTtsRate(this.rate);

  @override
  List<Object> get props => [rate];
}

class UpdateTtsVolume extends SettingsEvent {
  final double volume;
  const UpdateTtsVolume(this.volume);

  @override
  List<Object> get props => [volume];
}

class ToggleDnd extends SettingsEvent {
  final bool value;
  const ToggleDnd(this.value);

  @override
  List<Object> get props => [value];
}

class UpdateDndHours extends SettingsEvent {
  final int startHour;
  final int endHour;
  const UpdateDndHours({required this.startHour, required this.endHour});

  @override
  List<Object> get props => [startHour, endHour];
}

class ToggleDataSaver extends SettingsEvent {
  final bool value;
  const ToggleDataSaver(this.value);

  @override
  List<Object> get props => [value];
}

class ToggleAutoDarkMode extends SettingsEvent {
  final bool value;
  const ToggleAutoDarkMode(this.value);

  @override
  List<Object> get props => [value];
}

class ToggleReadingMode extends SettingsEvent {
  final bool value;
  const ToggleReadingMode(this.value);

  @override
  List<Object> get props => [value];
}

class ToggleFocusMode extends SettingsEvent {
  final bool value;
  const ToggleFocusMode(this.value);

  @override
  List<Object> get props => [value];
}

class ChangeAccentColor extends SettingsEvent {
  final int index;
  const ChangeAccentColor(this.index);

  @override
  List<Object> get props => [index];
}
