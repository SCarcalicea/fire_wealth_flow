import 'package:fire_wealth_flow/screen/investments/i18n/investments_key_words.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/localizations.dart';
import 'package:flutter/material.dart';

class AboutInvestment extends StatelessWidget{
  const AboutInvestment({super.key});

  @override
  Widget build(BuildContext context) {
    var localizations = InvestmentsManagementLocalizations.of(context)!;

    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(InvestmentsKeyWords.investmentAboutTitle),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            localizations.translate(InvestmentsKeyWords.investmentAboutContent)
          )
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localizations.translate(InvestmentsKeyWords.cancel)),
        ),
      ],
    );
  }

}