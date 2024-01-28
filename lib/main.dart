import 'package:fire_wealth_flow/route/page_content_builder_impl.dart';
import 'package:fire_wealth_flow/theme/theme_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'route/navigation_controller.dart';

void main() {
  runApp(
      MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => ThemeModel()),
            ChangeNotifierProvider(create: (context) => PageContentBuilderImpl())
          ],
          builder: ((context, child) => const MyApp())
      )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Flutter Demo',
        theme: Provider.of<ThemeModel>(context).currentTheme,
        // home: const PresentationPage(title: 'Flutter Demo Home Page'),
        home: const SafeArea(child: NavigationController())
    );
  }
}
