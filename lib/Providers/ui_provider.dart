import 'package:flutter/material.dart';
import 'package:lsc/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UiProvider extends ChangeNotifier {
  Locale? _locale ;

  Locale? get locale => _locale;
  bool get isLangSet => prefs.containsKey('language');
  bool get hasSeenOnboarding => prefs.getBool('hasSeenOnboarding') ?? false;


  UiProvider(){
    if(prefs.containsKey('language')){
      _locale =Locale( prefs.getString('language')!);
      notifyListeners();
    };
  }

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  bool get isAr => _locale.toString() == "ar";

  String get fontFamily => _locale.toString() == "ar" ? 'Almarai' : 'Rubik';

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void changeLanguage(Locale newLocale) {
    _locale = newLocale;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 150),() {
      notifyListeners();
    },);
  }

  Future<void> completeOnboarding() async {
    await prefs.setBool('hasSeenOnboarding', true);
    notifyListeners();
  }
}
