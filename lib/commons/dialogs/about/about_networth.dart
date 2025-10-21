import 'package:fire_wealth_flow/screen/expenses/i18n/expenses_key_words.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/net_worth/i18n/key_words.dart';
import 'package:fire_wealth_flow/screen/net_worth/i18n/localizations.dart';
import 'package:flutter/material.dart';

class AboutNetworth extends StatelessWidget{
  const AboutNetworth({super.key});

  @override
  Widget build(BuildContext context) {
    var localizations = NetWorthLocalizations.of(context)!;

    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(NetWorthKeyWords.aboutNetWorthTitle),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            localizations.translate(NetWorthKeyWords.aboutNetWorthContent)
          )
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localizations.translate(NetWorthKeyWords.cancel)),
        ),
      ],
    );
  }

}