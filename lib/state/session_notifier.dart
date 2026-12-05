import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/role.dart';

/// Session + theme state (Provider). No backend. B.4.
class SessionNotifier extends ChangeNotifier {
  AppUser? _user;
  ThemeMode _themeMode = ThemeMode.light;
  Locale? _locale;

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;
  Role? get role => _user?.role;
  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  void setLocale(Locale locale) {
    if (locale.languageCode != 'en' && locale.languageCode != 'ar') return;
    final selected = Locale(locale.languageCode);
    if (_locale == selected) return;
    _locale = selected;
    notifyListeners();
  }

  void signIn(AppUser user) {
    _user = user;
    notifyListeners();
  }

  void signOut() {
    _user = null;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleDark(bool dark) =>
      setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
}
