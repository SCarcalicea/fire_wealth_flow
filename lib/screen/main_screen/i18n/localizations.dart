import 'package:fire_wealth_flow/screen/main_screen/i18n/translations.dart';

import 'package:flutter/material.dart';

class MainScreenLocalizations {
  MainScreenLocalizations(this.locale);

  final Locale locale;

  static MainScreenLocalizations? of(BuildContext context) {
    return Localizations.of<MainScreenLocalizations>(
        context, MainScreenLocalizations);
  }

  static List<String> languages() => translations.keys.toList();

  String translate(String wordToBeTranslated) {
    return translations[locale.languageCode]![wordToBeTranslated]!;
  }
}
