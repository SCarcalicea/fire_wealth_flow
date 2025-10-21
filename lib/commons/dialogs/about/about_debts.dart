import 'package:fire_wealth_flow/screen/debts/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/expenses_key_words.dart';
import 'package:flutter/material.dart';

import '../../../screen/debts/i18n/debts_key_words.dart';

class AboutDebts extends StatelessWidget{
  const AboutDebts({super.key});

  @override
  Widget build(BuildContext context) {
    var localizations = DebtManagementLocalizations.of(context)!;

    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(DebtKeyWords.aboutDebtsTitle),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            localizations.translate(DebtKeyWords.aboutDebtsContent)
          )
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text("Cancel"),
        ),
      ],
    );
  }

}