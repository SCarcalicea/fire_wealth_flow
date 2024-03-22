import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'localizations.dart';

class MainScreenLocalizationsDelegate extends LocalizationsDelegate<MainScreenLocalizations> {

  const MainScreenLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => MainScreenLocalizations.languages().contains(locale.languageCode);

  @override
  Future<MainScreenLocalizations> load(Locale locale) {
    return SynchronousFuture<MainScreenLocalizations>(MainScreenLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<MainScreenLocalizations> old) => false;
}