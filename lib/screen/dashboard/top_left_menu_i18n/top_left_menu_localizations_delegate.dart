import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TopLeftMenuLocalizationsDelegate
    extends LocalizationsDelegate<TopLeftMenuLocalizations> {
  const TopLeftMenuLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      TopLeftMenuLocalizations.languages().contains(locale.languageCode);

  @override
  Future<TopLeftMenuLocalizations> load(Locale locale) {
    return SynchronousFuture<TopLeftMenuLocalizations>(
        TopLeftMenuLocalizations(locale));
  }

  @override
  bool shouldReload(
      covariant LocalizationsDelegate<TopLeftMenuLocalizations> old) =>
      false;
}
