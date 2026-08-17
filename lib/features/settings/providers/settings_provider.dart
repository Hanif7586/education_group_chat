import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool _isChatLockEnabled = false;
  String _chatLockPin = '';
  bool _isUnlockedForSession = false;
  bool _isAutoDeleteEnabled = false;
  int _autoDeleteMinutes = 5;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get isChatLockEnabled => _isChatLockEnabled;
  String get chatLockPin => _chatLockPin;
  bool get isUnlockedForSession => _isUnlockedForSession;
  bool get isAutoDeleteEnabled => _isAutoDeleteEnabled;
  int get autoDeleteMinutes => _autoDeleteMinutes;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    _isChatLockEnabled = prefs.getBool('is_chat_lock_enabled') ?? false;
    _chatLockPin = prefs.getString('chat_lock_pin') ?? '';
    _isAutoDeleteEnabled = prefs.getBool('is_auto_delete_enabled') ?? false;
    _autoDeleteMinutes = prefs.getInt('auto_delete_minutes') ?? 5;
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> setChatLockEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_chat_lock_enabled', value);
    _isChatLockEnabled = value;
    if (!value) {
      _isUnlockedForSession = false; // Lock immediately if disabled then re-enabled
    }
    notifyListeners();
  }

  Future<void> setChatLockPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chat_lock_pin', pin);
    _chatLockPin = pin;
    notifyListeners();
  }

  void unlockSession() {
    _isUnlockedForSession = true;
    notifyListeners();
  }

  Future<void> setAutoDeleteEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_auto_delete_enabled', value);
    _isAutoDeleteEnabled = value;
    notifyListeners();
  }

  Future<void> setAutoDeleteMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('auto_delete_minutes', minutes);
    _autoDeleteMinutes = minutes;
    notifyListeners();
  }
}
