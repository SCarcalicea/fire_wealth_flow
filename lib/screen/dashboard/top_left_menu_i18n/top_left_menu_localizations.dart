import 'package:flutter/material.dart';

import '../../dashboard/top_left_menu_i18n/top_left_menu_translations.dart';

class TopLeftMenuLocalizations {
  TopLeftMenuLocalizations(this.locale);

  final Locale locale;

  static TopLeftMenuLocalizations? of(BuildContext context) {
    return Localizations.of<TopLeftMenuLocalizations>(
        context, TopLeftMenuLocalizations);
  }

  static List<String> languages() => translations.keys.toList();

  String translate(String wordToBeTranslated) {
    return translations[locale.languageCode]![wordToBeTranslated]!;
  }
}