import 'package:fire_wealth_flow/theme/theme_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'navigation/navigation_controller.dart';
import 'navigation/page_content_builder_impl.dart';

void main() {
  runApp(
      MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => ThemeModel()),
            ChangeNotifierProvider(create: (context) => PageContentBuilderImpl())
          ],
          builder: ((context, child) => const FireWealthFlow())
      )
  );
}

class FireWealthFlow extends StatelessWidget {
  const FireWealthFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'FIRE Wealth Flow',
        theme: Provider.of<ThemeModel>(context).currentTheme,
        // home: const PresentationPage(title: 'Flutter Demo Home Page'),
        home: const SafeArea(child: NavigationController())
    );
  }
}
