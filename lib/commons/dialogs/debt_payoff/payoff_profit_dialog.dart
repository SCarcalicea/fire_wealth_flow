import 'package:fire_wealth_flow/commons/utils/math_utils.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../functions/snack_bar.dart';
import 'debt_payoff_dialog.dart';

class DebtPayoffProfitDialog extends StatefulWidget {
  const DebtPayoffProfitDialog({
    super.key,
  });

  @override
  State<DebtPayoffProfitDialog> createState() => _DebtPayoffProfitDialogState();
}

class _DebtPayoffProfitDialogState extends State<DebtPayoffProfitDialog> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    var localizations = TopLeftMenuLocalizations.of(context)!;
    String savingsByPayoff = '';
    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(TopLeftMenuKeywords.debtPayoffTitle),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          buildDebtPayoffDialog(localizations, _formKey),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.saveAndValidate()) {
              Map<String, dynamic> data = _formKey.currentState!.value;
              savingsByPayoff = _calculateSavings(
                  data[TopLeftMenuKeywords.loanBalance],
                  data[TopLeftMenuKeywords.annualInterestRate],
                  data[TopLeftMenuKeywords.remaining],
                  data[TopLeftMenuKeywords.monthlyPayment],
                  data[TopLeftMenuKeywords.extraMonthlyPayment],
                  localizations);
              showSnackBar(context, savingsByPayoff);
              Navigator.pop(context);
            }
          },
          child: Text(localizations.translate(TopLeftMenuKeywords.calculate)),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localizations.translate(TopLeftMenuKeywords.cancel)),
        ),
      ],
    );
  }

  String _calculateSavings(String balanceText, String interestRateText, String termText, String monthlyPaymentText, String extraPaymentText,
      TopLeftMenuLocalizations localizations) {
    double balance = double.parse(balanceText);
    double annualInterestRate = double.parse(interestRateText);
    int termMonths = int.parse(termText);
    double monthlyPayment = double.parse(monthlyPaymentText);
    double extraPayment = double.parse(extraPaymentText);

    double monthlyInterestRate = annualInterestRate / 12 / 100;
    double newMonthlyPayment = monthlyPayment + extraPayment;

    int newTermMonths = _calculateNewTermMonths(balance, monthlyInterestRate, newMonthlyPayment);
    double totalInterestPaid = _calculateTotalInterest(balance, monthlyInterestRate, monthlyPayment, termMonths);
    double totalInterestPaidWithExtra = _calculateTotalInterest(balance, monthlyInterestRate, newMonthlyPayment, newTermMonths);

    double savings = totalInterestPaid - totalInterestPaidWithExtra;

    return "${localizations.translate(TopLeftMenuKeywords.debtPayoffResponseLine1)} \$ ${getCompactFormatter().format(savings)} \n "
        "${localizations.translate(TopLeftMenuKeywords.debtPayoffResponseLine2)} \$ $newTermMonths";
  }

  int _calculateNewTermMonths(double principal, double monthlyInterestRate, double payment) {
    int months = 0;
    double balance = principal;
    while (balance > 0) {
      balance += balance * monthlyInterestRate - payment;
      months++;
      if (months > 1000) break;
    }
    return months;
  }

  double _calculateTotalInterest(double principal, double monthlyInterestRate, double payment, int months) {
    double totalInterest = 0.0;
    double balance = principal;
    for (int i = 0; i < months; i++) {
      double interest = balance * monthlyInterestRate;
      balance += interest - payment;
      if (balance < 0) break;
      totalInterest += interest;
    }
    return totalInterest;
  }
}
