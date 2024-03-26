import 'package:flutter/material.dart';

import '../../expenses/i18n/translations.dart';

class IncomeExpensesLocalizations {
  IncomeExpensesLocalizations(this.locale);

  final Locale locale;

  static IncomeExpensesLocalizations? of(BuildContext context) {
    return Localizations.of<IncomeExpensesLocalizations>(context, IncomeExpensesLocalizations);
  }

  static List<String> languages () => translations.keys.toList();

  String translate(String wordToBeTranslated) {
    return translations[locale.languageCode]![wordToBeTranslated]!;
  }
}