import 'package:fire_wealth_flow/commons/dialogs/time_till_fire/fire_dialog.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../../screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import '../../functions/snack_bar.dart';

class TimeTillFireDialog extends StatefulWidget {
  const TimeTillFireDialog({
    super.key,
  });

  @override
  State<TimeTillFireDialog> createState() => _TimeTillFireDialogState();
}

class _TimeTillFireDialogState extends State<TimeTillFireDialog> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    var localizations = TopLeftMenuLocalizations.of(context)!;
    String timeTillFire = '';
    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(TopLeftMenuKeywords.timeTillFire),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          buildTTFDialog(localizations, _formKey),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.saveAndValidate()) {
              Map<String, dynamic> data = _formKey.currentState!.value;
              timeTillFire = _calculateFIRE(data[TopLeftMenuKeywords.monthlySpending], data[TopLeftMenuKeywords.monthlySavings],
                  data[TopLeftMenuKeywords.annualReturn], data[TopLeftMenuKeywords.initialSavings], localizations);
              showSnackBar(context, timeTillFire);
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

  String _calculateFIRE(String monthlySpendingText, String monthlySavingsText, String annualReturnsText, String initialSavingsText,
      TopLeftMenuLocalizations localizations) {
    double monthlySpending = double.tryParse(monthlySpendingText) ?? 0;
    double monthlySavings = double.tryParse(monthlySavingsText) ?? 0;
    double annualReturnRate = double.tryParse(annualReturnsText) ?? 0;
    double initialSavings = double.tryParse(initialSavingsText) ?? 0;

    double annualSavings = monthlySavings * 12;
    double totalSavingsNeeded = monthlySpending * 12 * 25; // Using the 25x rule for simplicity

    // Calculate years to FIRE without investment
    double currentSavings = initialSavings;
    int yearsUntilFIREWithoutInvestment = 0;
    while (currentSavings < totalSavingsNeeded) {
      currentSavings += annualSavings;
      yearsUntilFIREWithoutInvestment++;
    } // Calculate years until FIRE

    // Calculate years to FIRE with ETF investment
    currentSavings = initialSavings;
    int yearsUntilFIREWithInvestment = 0;
    while (currentSavings < totalSavingsNeeded) {
      currentSavings += annualSavings + (currentSavings * (annualReturnRate / 100));
      yearsUntilFIREWithInvestment++;
    }

    return '${localizations.translate(TopLeftMenuKeywords.timeTillFireResponseLine1)} $yearsUntilFIREWithoutInvestment \n'
        '${localizations.translate(TopLeftMenuKeywords.timeTillFireResponseLine1)} $yearsUntilFIREWithInvestment';
  }
}
