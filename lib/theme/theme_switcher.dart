import 'package:fire_wealth_flow/theme/theme_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// This object represents a switch used for the dynamic change of the theme
class ThemeSwitcher extends StatelessWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Text('Dark Mode'),
            Switch(
              value: Provider.of<ThemeModel>(context).currentTheme ==
                  ThemeModel.darkTheme(),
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