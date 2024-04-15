import 'package:flutter/material.dart';

import '../../screen/main_screen/i18n/localizations.dart';
import '../../screen/main_screen/i18n/main_screen_key_words.dart';

class ComingSoon extends StatelessWidget {
  const ComingSoon({
    super.key,
    required this.textStyle,
  });

  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    var mainScreenLocalizations = MainScreenLocalizations.of(context)!;
    return Placeholder(
        child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(mainScreenLocalizations.translate(MainScreenKeyWords.comingSoon),
                  style: textStyle),
            )
        )
    );
  }
}