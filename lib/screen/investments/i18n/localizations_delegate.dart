import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'localizations.dart';

class InvestmentsManagementLocalizationsDelegate
    extends LocalizationsDelegate<InvestmentsManagementLocalizations> {
  const InvestmentsManagementLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      InvestmentsManagementLocalizations.languages().contains(locale.languageCode);

  @override
  Future<InvestmentsManagementLocalizations> load(Locale locale) {
    return SynchronousFuture<InvestmentsManagementLocalizations>(
        InvestmentsManagementLocalizations(locale));
  }

  @override
  bool shouldReload(
          covariant LocalizationsDelegate<InvestmentsManagementLocalizations> old) =>
      false;
}
