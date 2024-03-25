import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../screen/main_screen/i18n/key_words.dart';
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
              localizations.translate(KeyWords.debtTitle),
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
              localizations.translate(KeyWords.debtValue),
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
              localizations.translate(KeyWords.period),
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
              localizations.translate(KeyWords.yield),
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
                localizations.translate(KeyWords.income),
                hintText: localizations
                    .translate(KeyWords.incomeDetails)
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
              localizations.translate(KeyWords.payment),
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
              localizations.translate(KeyWords.debtResellValue),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ]))
      ]));
}