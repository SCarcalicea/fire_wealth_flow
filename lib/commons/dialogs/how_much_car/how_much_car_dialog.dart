import 'dart:math' as math;

import 'package:fire_wealth_flow/commons/dialogs/how_much_car/car_dialog.dart';
import 'package:fire_wealth_flow/commons/utils/math_utils.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../../screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import '../../functions/snack_bar.dart';

class HowMuchCarDialog extends StatefulWidget {
  const HowMuchCarDialog({
    super.key,
  });

  @override
  State<HowMuchCarDialog> createState() => _HowMuchCarDialogState();
}

class _HowMuchCarDialogState extends State<HowMuchCarDialog> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    var localizations = TopLeftMenuLocalizations.of(context)!;
    String maxCarPriceString = '';

    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(TopLeftMenuKeywords.howMuchCarTitle),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          buildCarDialog(localizations, _formKey),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.saveAndValidate()) {
              Map<String, dynamic> data = _formKey.currentState!.value;
              maxCarPriceString =
                  _calculateAffordableCarPrice(data[TopLeftMenuKeywords.monthlyIncome], data[TopLeftMenuKeywords.annualInterestRate], localizations);
              showSnackBar(context, maxCarPriceString);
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

  String _calculateAffordableCarPrice(String monthlyIncomeText, String annualInterestRateText, TopLeftMenuLocalizations localizations) {
    double monthlyIncome = double.tryParse(monthlyIncomeText) ?? 0;
    double annualInterestRate = double.tryParse(annualInterestRateText) ?? 0;

    double monthlyInterestRate = annualInterestRate / 12 / 100;
    int totalPayments = 48; // 4 years

    double monthlyPayment = monthlyIncome * 0.10;
    double loanAmount = monthlyPayment * (1 - math.pow(1 + monthlyInterestRate, -totalPayments)) / monthlyInterestRate;
    double maxCarPrice = loanAmount / 0.80; // Now calculates total car value from the loan amount

    // Calculate the down payment explicitly as 20% of the calculated max car price
    double downPayment = maxCarPrice * 0.20;

    return "${localizations.translate(TopLeftMenuKeywords.howMuchCarResponseLine1)} \$ ${getCompactFormatter().format(maxCarPrice)}\n"
        "${localizations.translate(TopLeftMenuKeywords.howMuchCarResponseLine2)} \$ ${getCompactFormatter().format(downPayment)}";
  }

}
