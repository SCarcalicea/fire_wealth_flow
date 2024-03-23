import 'package:fire_wealth_flow/theme/theme_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// This object represents a switch used for the dynamic change of the theme
class ThemeSwitcher extends StatelessWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.only(top: 10, bottom: 10, left: 20, right: 20),
        child: Row(
          children: [
            Text(
                'Dark Mode',
                style: Theme.of(context).textTheme.titleMedium
            ),
            const SizedBox(width: 20),
            Switch(
              value: Provider.of<ThemeModel>(context).currentTheme.colorScheme.brightness == Brightness.dark,
              onChanged: (value) {
                Provider.of<ThemeModel>(context, listen: false).toggleTheme();
              },
            ),
          ],
        ),
      ),
    );
  }
}

