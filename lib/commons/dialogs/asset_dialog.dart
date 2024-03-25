import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../screen/net_worth/i18n/key_words.dart';
import '../../screen/net_worth/i18n/localizations.dart';
import '../../screen/net_worth/screen_data_model/asset.dart';

FormBuilder buildAssetDialog(
    NetWorthLocalizations localizations,
    GlobalKey<FormBuilderState> formKey,
    Asset asset
    ) {
  return FormBuilder(
      key: formKey,
      child: Column(children: [
        FormBuilderTextField(
            name: 'title',
            initialValue: asset.title,
            decoration: InputDecoration(
              labelText:
              localizations.translate(NetWorthKeyWords.assetTitle),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minWordsCount(1),
            ])),
        FormBuilderTextField(
            name: 'value',
            initialValue: asset.value.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(NetWorthKeyWords.assetValue),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.numeric(),
              FormBuilderValidators.min(1)
            ])),
        FormBuilderTextField(
            name: 'monthlyIncome',
            initialValue: asset.monthlyIncome.toString(),
            decoration: InputDecoration(
              labelText:
              localizations.translate(NetWorthKeyWords.assetMonthlyIncome),
            ),
            validator: FormBuilderValidators.numeric()
        ),
      ]));
}