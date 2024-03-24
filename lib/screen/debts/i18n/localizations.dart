import 'package:flutter/material.dart';

import '../../debts/i18n/translations.dart';

class DebtManagementLocalizations {
  DebtManagementLocalizations(this.locale);

  final Locale locale;

  static DebtManagementLocalizations? of(BuildContext context) {
    return Localizations.of<DebtManagementLocalizations>(
        context, DebtManagementLocalizations);
  }

  static List<String> languages() => translations.keys.toList();

  String translate(String wordToBeTranslated) {
    return translations[locale.languageCode]![wordToBeTranslated]!;
  }
}
