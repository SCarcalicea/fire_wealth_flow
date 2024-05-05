import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_keywords.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:intl/intl.dart';

FormBuilder buildMonthSelectorDialog(
    TopLeftMenuLocalizations localizations,
    GlobalKey<FormBuilderState> formKey,
    ) {

  String startDate = "01.02.2024";
  DateFormat format = DateFormat('dd.MM.yyyy');

  return FormBuilder(
      key: formKey,
      child: Column(children: [
        FormBuilderDateRangePicker(
            name: TopLeftMenuKeywords.monthPicker,
            decoration: InputDecoration(labelText: localizations.translate(TopLeftMenuKeywords.monthPicker)),
            firstDate: format.parse(startDate),
            lastDate: DateTime.now(),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
            ])),
      ]));
}
