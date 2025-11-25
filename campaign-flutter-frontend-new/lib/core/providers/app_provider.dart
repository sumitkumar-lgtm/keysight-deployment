import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  String? languageCode;
  bool changeLanguage = false;

  void updateLanguageCode(final String lnCode) {
    languageCode = lnCode;
    changeLanguage = true;
    notifyListeners();
  }
}
