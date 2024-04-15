import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

FormBuilder buildCarDialog(
    TopLeftMenuLocalizations localizations,
    GlobalKey<FormBuilderState> formKey
    ) {
  return FormBuilder(
      key: formKey,
      child: Column(children: [
        FormBuilderTextField(
            name: TopLeftMenuKeywords.monthlyIncome,
            decoration: InputDecoration(
              labelText: localizations.translate(TopLeftMenuKeywords.monthlyIncome)
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric()
            ])),
        FormBuilderTextField(
            name: TopLeftMenuKeywords.annualInterestRate,
            decoration: InputDecoration(
                labelText: localizations.translate(TopLeftMenuKeywords.annualInterestRate)
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: TopLeftMenuKeywords.years,
            initialValue: '4',
            enabled: false,
            decoration: InputDecoration(labelText: localizations.translate(TopLeftMenuKeywords.years)),
            validator: FormBuilderValidators.integer()),
      ]));
}
