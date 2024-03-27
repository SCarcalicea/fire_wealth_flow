import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../screen/main_screen/i18n/main_screen_key_words.dart';
import '../../screen/main_screen/i18n/localizations.dart';
import '../../screen/main_screen/screen_data_model/debt.dart';

FormBuilder buildDebtDialog(
    MainScreenLocalizations localizations,
    GlobalKey<FormBuilderState> formKey,
    Debt debt
    ) {
  return FormBuilder(
      key: formKey,
      child: Column(children: [
        FormBuilderTextField(
            name: 'title',
            initialValue: debt.title,
            decoration: InputDecoration(
              labelText:
              localizations.translate(MainScreenKeyWords.debtTitle),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minWordsCount(1),
            ])),
        FormBuilderTextField(
            name: 'debt',
            initialValue: debt.debt.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(MainScreenKeyWords.debtValue),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: 'period',
            initialValue: debt.period.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(MainScreenKeyWords.period),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: 'yield',
            initialValue: debt.yield.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(MainScreenKeyWords.yield),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: 'income',
            initialValue: debt.income.toString(),
            decoration: InputDecoration(
                labelText:
                localizations.translate(MainScreenKeyWords.income),
                hintText: localizations
                    .translate(MainScreenKeyWords.incomeDetails)
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: 'payment',
            initialValue: debt.payment.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(MainScreenKeyWords.payment),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: 'debtReselValue',
            initialValue: debt.debtReselValue.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(MainScreenKeyWords.debtResellValue),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ]))
      ]));
}