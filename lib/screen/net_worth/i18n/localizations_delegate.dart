import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'localizations.dart';

class NetWorthLocalizationsDelegate
    extends LocalizationsDelegate<NetWorthLocalizations> {
  const NetWorthLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      NetWorthLocalizations.languages().contains(locale.languageCode);

  @override
  Future<NetWorthLocalizations> load(Locale locale) {
    return SynchronousFuture<NetWorthLocalizations>(
        NetWorthLocalizations(locale));
  }

  @override
  bool shouldReload(
          covariant LocalizationsDelegate<NetWorthLocalizations> old) =>
      false;
}
