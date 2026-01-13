// FILE: lib/services/app_settings_service.dart
// Service to manage app settings including UI version toggle

import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsService {
  static final AppSettingsService _instance = AppSettingsService._internal();
  factory AppSettingsService() => _instance;
  AppSettingsService._internal();

  static const String _useNewUIKey = 'use_new_subject_ui';

  // Get whether to use new UI
  Future<bool> useNewSubjectUI() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_useNewUIKey) ?? true; // Default to new UI
  }

  // Set UI preference
  Future<void> setUseNewSubjectUI(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useNewUIKey, value);
  }

  // Toggle UI
  Future<bool> toggleSubjectUI() async {
    final current = await useNewSubjectUI();
    await setUseNewSubjectUI(!current);
    return !current;
  }
}
