import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/main_screen_key_words.dart';
import 'package:flutter/material.dart';

class DestinationsConfiguration {
  List<PageDestinationModel> destinations = [];

  DestinationsConfiguration(MainScreenLocalizations localizations) {
    destinations = <PageDestinationModel>[
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.investment),
          const Icon(Icons.trending_up),
          const Icon(Icons.trending_up_outlined)),
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.incomeAndExpenses),
          const Icon(Icons.attach_money),
          const Icon(Icons.attach_money_outlined)),
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.dashboard),
          const Icon(Icons.dashboard),
          const Icon(Icons.dashboard_outlined)),
      PageDestinationModel(localizations.translate(MainScreenKeyWords.netWorth),
          const Icon(Icons.money), const Icon(Icons.money_outlined)),
      PageDestinationModel(localizations.translate(MainScreenKeyWords.debt),
          const Icon(Icons.money_off), const Icon(Icons.money_off_outlined)),
      PageDestinationModel(localizations.translate(MainScreenKeyWords.import),
          const Icon(Icons.hub), const Icon(Icons.hub_outlined)),
    ];
  }
}
