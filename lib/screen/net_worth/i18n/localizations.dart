import 'package:fire_wealth_flow/screen/net_worth/i18n/translations.dart';
import 'package:flutter/material.dart';

class NetWorthLocalizations {
  NetWorthLocalizations(this.locale);

  final Locale locale;

  static NetWorthLocalizations? of(BuildContext context) {
    return Localizations.of<NetWorthLocalizations>(
        context, NetWorthLocalizations);
  }

  static List<String> languages() => translations.keys.toList();

  String translate(String wordToBeTranslated) {
    return translations[locale.languageCode]![wordToBeTranslated]!;
  }
}
