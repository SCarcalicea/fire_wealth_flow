import 'dart:math' as math;

import 'package:fire_wealth_flow/commons/dialogs/how_much_house/house_dialog.dart';
import 'package:fire_wealth_flow/commons/utils/math_utils.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../functions/snack_bar.dart';

class HowMuchHouseDialog extends StatefulWidget {
  const HowMuchHouseDialog({
    super.key,
  });

  @override
  State<HowMuchHouseDialog> createState() => _HowMuchHouseDialogState();
}

class _HowMuchHouseDialogState extends State<HowMuchHouseDialog> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    var localizations = TopLeftMenuLocalizations.of(context)!;
    String maxHousePrice = '';

    return AlertDialog(
      title:
          FittedBox(fit: BoxFit.scaleDown, child: Text(localizations.translate(TopLeftMenuKeywords.howMuchHouseTitle), textAlign: TextAlign.center)),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          buildHouseDialog(localizations, _formKey),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.saveAndValidate()) {
              Map<String, dynamic> data = _formKey.currentState!.value;
              maxHousePrice = _calculateAffordableHousePrice(data[TopLeftMenuKeywords.monthlyIncome], data[TopLeftMenuKeywords.annualInterestRate],
                  data[TopLeftMenuKeywords.howManyYears], localizations);
              showSnackBar(context, maxHousePrice);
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

  String _calculateAffordableHousePrice(
      String monthlyIncomeText, String annualInterestRateText, String yearsToPay, TopLeftMenuLocalizations localizations) {
    double monthlyIncome = double.tryParse(monthlyIncomeText) ?? 0;
    double annualInterestRate = double.tryParse(annualInterestRateText) ?? 0;

    double monthlyInterestRate = annualInterestRate / 12 / 100;
    int totalPayments = int.tryParse(yearsToPay) ?? 30 * 12; // 30 years

    double monthlyPayment = monthlyIncome * 0.35;
    double loanAmount = monthlyPayment * (1 - math.pow(1 + monthlyInterestRate, -totalPayments)) / monthlyInterestRate;
    double maxHousePrice = loanAmount / 0.80;

    double downPayment = maxHousePrice * 0.20;

    return "${localizations.translate(TopLeftMenuKeywords.howMuchHouseResponseLine1)} \$${getCompactFormatter().format(maxHousePrice)}\n"
        "${localizations.translate(TopLeftMenuKeywords.howMuchHouseResponseLine2)} \$${getCompactFormatter().format(downPayment)}";
  }
}
