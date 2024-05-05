import 'package:fire_wealth_flow/commons/dialogs/month_selector/month_selector.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import '../../../screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';

class MonthSelectorDialog extends StatefulWidget {

  final IncomeExpensesState incomeExpensesState;

  const MonthSelectorDialog({
    super.key, required this.incomeExpensesState,
  });

  @override
  State<MonthSelectorDialog> createState() => _MonthSelectorDialogState();
}

class _MonthSelectorDialogState extends State<MonthSelectorDialog> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    var localizations = TopLeftMenuLocalizations.of(context)!;
    return AlertDialog(
      title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            localizations.translate(TopLeftMenuKeywords.monthPicker),
            textAlign: TextAlign.center,
          )),
      content: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          buildMonthSelectorDialog(localizations, _formKey),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.saveAndValidate()) {
              Map<String, dynamic> data = _formKey.currentState!.value;
              DateTimeRange pickedInterval = data[TopLeftMenuKeywords.monthPicker];
              DateTime startTime = pickedInterval.start;
              DateTime endTime = pickedInterval.end;
              widget.incomeExpensesState.setPeriod(startTime, endTime);
              Navigator.pop(context);
            }
          },
          child: Text(localizations.translate(TopLeftMenuKeywords.ok)),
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

}
