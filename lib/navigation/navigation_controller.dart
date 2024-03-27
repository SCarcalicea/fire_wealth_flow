import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'page_content_builder_impl.dart';
import 'destination_configuration.dart';

class NavigationController extends StatefulWidget {
  const NavigationController({super.key});

  @override
  State<NavigationController> createState() =>
      _NavigationControllerState();
}

class _NavigationControllerState extends State<NavigationController> {

  @override
  Widget build(BuildContext context) {

    MainScreenLocalizations localizations = MainScreenLocalizations.of(context)!;
    DestinationsConfiguration configuration = DestinationsConfiguration(localizations);

    LargeMediumScreenHandler largeOrMediumScreen = LargeMediumScreenHandler(
        destinations: configuration.destinations,
        contentBuilderListener: Provider.of<PageContentBuilderImpl>(context),
        contentBuilderNoListen: Provider.of<PageContentBuilderImpl>(context));

    SmallScreenHandler smallScreen = SmallScreenHandler(
        destinations: configuration.destinations,
        contentBuilderListener: Provider.of<PageContentBuilderImpl>(context),
        contentBuilderNoListen: Provider.of<PageContentBuilderImpl>(context));

    return MediaQuery.of(context).size.width > 500
        ? largeOrMediumScreen
        : smallScreen;
  }
}
