import 'package:fire_wealth_flow/screen/expenses/i18n/expenses_key_words.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/localizations.dart';
import 'package:flutter/material.dart';

class AboutExpenses extends StatelessWidget{
  const AboutExpenses({super.key});

  @override
  Widget build(BuildContext context) {
    var localizations = IncomeExpensesLocalizations.of(context)!;

    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(ExpensesKeyWords.aboutExpensesTitle),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            localizations.translate(ExpensesKeyWords.aboutExpensesContent)
          )
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localizations.translate(ExpensesKeyWords.cancel)),
        ),
      ],
    );
  }

}