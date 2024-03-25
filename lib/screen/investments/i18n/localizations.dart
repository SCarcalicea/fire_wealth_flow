import 'package:flutter/material.dart';

import '../../investments/i18n/translations.dart';

class InvestmentsManagementLocalizations {
  InvestmentsManagementLocalizations(this.locale);

  final Locale locale;

  static InvestmentsManagementLocalizations? of(BuildContext context) {
    return Localizations.of<InvestmentsManagementLocalizations>(
        context, InvestmentsManagementLocalizations);
  }

  static List<String> languages() => translations.keys.toList();

  String translate(String wordToBeTranslated) {
    return translations[locale.languageCode]![wordToBeTranslated]!;
  }
}
