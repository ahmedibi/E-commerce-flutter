import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../l10n/app_localizations.dart';  // << إضافة هذا السطر

class SettingsState {
  final ThemeMode themeMode;
  final Locale locale;
  final bool seenWelcome;
  final bool seenOnboarding;

  SettingsState({
    required this.themeMode,
    required this.locale,
    required this.seenWelcome,
    this.seenOnboarding = false,
  });
}

class SettingsCubit extends Cubit<SettingsState> {
  final Box _box = Hive.box('settings');

  SettingsCubit() : super(SettingsState(
    themeMode: ThemeMode.light,
    locale: const Locale('en', 'US'),
    seenWelcome: false,
    seenOnboarding: false,
  ));

  void loadFromStorage() {
    final t = _box.get('theme', defaultValue: 'light') as String;
    final lang = _box.get('lang', defaultValue: 'en') as String;
    final seen = _box.get('seen_welcome', defaultValue: false) as bool;
    final seenOnboarding = _box.get('seen_onboarding', defaultValue: false) as bool;

    emit(SettingsState(
      themeMode: t == 'dark' ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(lang, lang == 'ar' ? 'EG' : 'US'),
      seenWelcome: seen,
      seenOnboarding: seenOnboarding,
    ));
  }

  void toggleTheme() {
    final isDark = state.themeMode == ThemeMode.dark;
    final newMode = isDark ? ThemeMode.light : ThemeMode.dark;
    _box.put('theme', newMode == ThemeMode.dark ? 'dark' : 'light');
    emit(SettingsState(
      themeMode: newMode,
      locale: state.locale,
      seenWelcome: state.seenWelcome,
      seenOnboarding: state.seenOnboarding,
    ));
  }

  void setLanguage(String langCode) {
    _box.put('lang', langCode);
    emit(SettingsState(
      themeMode: state.themeMode,
      locale: Locale(langCode, langCode == 'ar' ? 'EG' : 'US'),
      seenWelcome: state.seenWelcome,
      seenOnboarding: state.seenOnboarding,
    ));
  }

  void setSeenWelcome() {
    _box.put('seen_welcome', true);
    emit(SettingsState(
      themeMode: state.themeMode,
      locale: state.locale,
      seenWelcome: true,
      seenOnboarding: state.seenOnboarding,
    ));
  }

  void setSeenOnboarding() {
    _box.put('seen_onboarding', true);
    emit(SettingsState(
      themeMode: state.themeMode,
      locale: state.locale,
      seenWelcome: state.seenWelcome,
      seenOnboarding: true,
    ));
  }
}
