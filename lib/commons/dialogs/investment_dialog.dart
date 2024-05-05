import 'package:fire_wealth_flow/commons/utils/investment_type_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../screen/investments/i18n/investments_key_words.dart';
import '../../screen/investments/i18n/localizations.dart';
import '../../screen/investments/screen_data_model/investment.dart';

FormBuilder buildInvestmentDialog(
    InvestmentsManagementLocalizations localizations,
    GlobalKey<FormBuilderState> formKey,
    Investment investment) {
  return FormBuilder(
      key: formKey,
      child: Column(children: [
        FormBuilderTextField(
            name: 'instrumentName',
            initialValue: investment.instrumentName,
            decoration: InputDecoration(
              labelText: localizations
                  .translate(InvestmentsKeyWords.investmentTitle),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minWordsCount(1),
            ])),
        FormBuilderTextField(
            name: 'amount',
            initialValue: investment.amount.toString(),
            decoration: InputDecoration(
              labelText: localizations
                  .translate(InvestmentsKeyWords.investedInitially),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderTextField(
            name: 'reselValue',
            initialValue: investment.reselValue.toString(),
            decoration: InputDecoration(
              labelText: localizations
                  .translate(InvestmentsKeyWords.currentValue),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
            ])),
        FormBuilderDropdown(
            name: 'type',
            initialValue: investment.type.name,
            items: List.of(InvestmentType.values
                .map((e) => e.name)
                .toList())
                .map((type) => DropdownMenuItem<String>(
              alignment: AlignmentDirectional.center,
                value: type,
                child: Text(localizations.translate(
                    mapInvestmentTypeToKeyword(InvestmentType.values
                        .firstWhere((element) => element.name == type))))
            ))
                .toList())
      ]));
}