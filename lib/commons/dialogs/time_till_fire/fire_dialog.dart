import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

FormBuilder buildTTFDialog(
    TopLeftMenuLocalizations localizations,
    GlobalKey<FormBuilderState> formKey,
    ) {
  return FormBuilder(
      key: formKey,
      child: Column(children: [
        FormBuilderTextField(
            name: TopLeftMenuKeywords.initialSavings,
            initialValue: '0',
            decoration: InputDecoration(labelText: localizations.translate(TopLeftMenuKeywords.initialSavings)),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: TopLeftMenuKeywords.monthlySpending,
            decoration: InputDecoration(labelText: localizations.translate(TopLeftMenuKeywords.monthlySpending)),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: TopLeftMenuKeywords.monthlySavings,
            decoration: InputDecoration(labelText: localizations.translate(TopLeftMenuKeywords.monthlySavings)),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
              FormBuilderValidators.min(0, inclusive: false)
            ])),
        FormBuilderTextField(
            name: TopLeftMenuKeywords.annualReturn,
            decoration: InputDecoration(labelText: localizations.translate(TopLeftMenuKeywords.annualReturn)),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
              FormBuilderValidators.min(0, inclusive: false)
            ])),
      ]));
}
