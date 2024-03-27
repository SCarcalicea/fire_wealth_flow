import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/main_screen_key_words.dart';
import 'package:flutter/material.dart';

class DestinationsConfiguration {

  List<PageDestinationModel> destinations = [];

  DestinationsConfiguration(MainScreenLocalizations localizations) {

    destinations = <PageDestinationModel>[
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.investment), Icon(Icons.trending_up), Icon(Icons.trending_up_outlined)),
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.incomeAndExpenses), Icon(Icons.attach_money), Icon(Icons.attach_money_outlined)),
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.dashboard), Icon(Icons.dashboard), Icon(Icons.dashboard_outlined)),
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.netWorth), Icon(Icons.money), Icon(Icons.money_outlined)),
      PageDestinationModel(
          localizations.translate(MainScreenKeyWords.debt), Icon(Icons.money_off), Icon(Icons.money_off_outlined)),
    ];
  }
}