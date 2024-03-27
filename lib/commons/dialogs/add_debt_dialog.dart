import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import 'debt_dialog.dart';
import '../../screen/main_screen/i18n/main_screen_key_words.dart';
import '../../screen/main_screen/i18n/localizations.dart';
import '../../screen/main_screen/screen_data_model/debt.dart';

class AddDebtDialog extends StatefulWidget {
  final List<Debt> debts;

  const AddDebtDialog({
    super.key,
    required this.debts,
  });

  @override
  State<AddDebtDialog> createState() => _AddDebtDialogState();
}

class _AddDebtDialogState extends State<AddDebtDialog> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  List<Debt> get debts => widget.debts;

  _AddDebtDialogState();

  @override
  Widget build(BuildContext context) {
    var localizations = MainScreenLocalizations.of(context)!;

    return AlertDialog(
      title: Text(localizations.translate(MainScreenKeyWords.addDebtDialogTitle)),
      content: SingleChildScrollView(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              buildDebtDialog(localizations, _formKey, Debt.empty()) // TODO: Check initial setting for default values. Are the hints still available???
            ]),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localizations.translate(MainScreenKeyWords.cancel)),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.saveAndValidate()) {
              Map<String, dynamic> data = _formKey.currentState!.value;
              debts.add(Debt(
                  title: data['title'],
                  debt: double.parse(data['debt']),
                  income: double.parse(data['income']),
                  payment: double.parse(data['payment']),
                  period: int.parse(data['period']),
                  yield: double.parse(data['yield']),
                  debtReselValue: double.parse(data['debtReselValue'])));

              Navigator.pop(context, debts);
            }
          },
          child: Text(localizations.translate(MainScreenKeyWords.add)),
        ),
      ],
    );
  }
}
