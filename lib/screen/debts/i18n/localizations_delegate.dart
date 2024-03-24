import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'localizations.dart';

class DebtManagementLocalizationsDelegate
    extends LocalizationsDelegate<DebtManagementLocalizations> {
  const DebtManagementLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      DebtManagementLocalizations.languages().contains(locale.languageCode);

  @override
  Future<DebtManagementLocalizations> load(Locale locale) {
    return SynchronousFuture<DebtManagementLocalizations>(
        DebtManagementLocalizations(locale));
  }

  @override
  bool shouldReload(
          covariant LocalizationsDelegate<DebtManagementLocalizations> old) =>
      false;
}
