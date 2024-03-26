import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'localizations.dart';

class IncomeExpensesLocalizationsDelegate extends LocalizationsDelegate<IncomeExpensesLocalizations> {

  const IncomeExpensesLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => IncomeExpensesLocalizations.languages().contains(locale.languageCode);

  @override
  Future<IncomeExpensesLocalizations> load(Locale locale) {
    return SynchronousFuture<IncomeExpensesLocalizations>(IncomeExpensesLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<IncomeExpensesLocalizations> old) => false;
}