import 'package:fire_wealth_flow/theme/theme_switcher.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _Dashboard();
}

class _Dashboard extends State<Dashboard> {

  ThemeSwitcher switcher = ThemeSwitcher();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(
            child: Column(
                children: [
                  const Text('Dashboard screen'),
                  switcher.switchTheme(context)
                ]
            )
        )
    );
  }
}