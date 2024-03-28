import 'package:fire_core_components/fire_core_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:provider/provider.dart';

import '../../../commons/widgets/user_profile_action.dart';
import '../i18n/main_screen_key_words.dart';
import '../i18n/localizations.dart';
import '../../debts/screen_data_model/debt.dart';
import '../screen_data_model/user_settings.dart';
import '../screen_state/auth_state.dart';
import '../../../commons/dialogs/add_debt_dialog.dart';

class InitialSettings extends StatefulWidget {
  const InitialSettings({super.key});

  static const bool hiddenUserId = true;

  @override
  State<InitialSettings> createState() => _InitialSettingsState();
}

class _InitialSettingsState extends State<InitialSettings> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  List<Debt> debts = [];

  @override
  Widget build(BuildContext context) {
    final localizations = MainScreenLocalizations.of(context)!;

    TextStyle? hintStyle = Theme.of(context).textTheme.labelSmall;

    return ScrollableScaffold(
        title: Text(localizations.translate(MainScreenKeyWords.initialSettings)),
        headerExpandedHeight: 0.18,
        floatingActionButton:
            Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
          return FloatingActionButton(
            onPressed: () {
              if (_formKey.currentState!.saveAndValidate()) {
                final Map<String, dynamic> formData =
                    _formKey.currentState!.value;
                String userId = fireAuthState.userId!;

                UserSettings userSettings = UserSettings(
                    userId: userId,
                    activeIncome: formData['activeIncome'],
                    passiveIncome: formData['passiveIncome'],
                    monthlyExpenses: formData['monthlyExpenses'],
                    debts: debts);

                fireAuthState.create(userSettings);
              }
            },
            child: const Icon(Icons.save),
          );
        }),
        actions: const [
          UserProfileAction()
        ],
        body: [
          Padding(
            padding: const EdgeInsets.only(top: 40.0, left: 20.0, right: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                FormBuilder(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FormBuilderTextField(
                          name: 'activeIncome',
                          decoration: InputDecoration(
                              labelText: localizations
                                  .translate(MainScreenKeyWords.activeIncome),
                              hintText: localizations
                                  .translate(MainScreenKeyWords.activeIncomeHint),
                              hintStyle: hintStyle),
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(),
                            FormBuilderValidators.numeric(),
                          ])),
                      FormBuilderTextField(
                          name: 'passiveIncome',
                          decoration: InputDecoration(
                              labelText: localizations
                                  .translate(MainScreenKeyWords.passiveIncomeInitialConfig),
                              hintText: localizations
                                  .translate(MainScreenKeyWords.passiveIncomeHint),
                              hintStyle: hintStyle),
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(),
                            FormBuilderValidators.numeric(),
                          ])),
                      FormBuilderTextField(
                          name: 'monthlyExpenses',
                          decoration: InputDecoration(
                              labelText: localizations
                                  .translate(MainScreenKeyWords.monthlyExpenses),
                              hintText: localizations
                                  .translate(MainScreenKeyWords.monthlyExpensesHint),
                              hintStyle: hintStyle),
                          validator: FormBuilderValidators.compose([
                            FormBuilderValidators.required(),
                            FormBuilderValidators.numeric(),
                          ]))
                    ],
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AddDebtDialog(debts: debts);
                            },
                          ).then((_) => setState(() {}));
                        },
                        child: Text(localizations.translate(MainScreenKeyWords.addDebt))),
                  ),
                ),
                if (debts.isNotEmpty)
                  Flexible(
                    fit: FlexFit.loose,
                    child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: debts.length,
                        itemBuilder: (context, index) {
                          Debt debt = debts[index];
                          return Dismissible(
                            key: Key(debt.title),
                            onDismissed: (direction) {
                              setState(() {
                                debts.removeAt(index);
                              });
                            },
                            background: Container(
                                alignment: Alignment.center,
                                color: Colors.red,
                                child: Text(
                                    localizations.translate(MainScreenKeyWords.delete))),
                            child: Card(
                              child: ListTile(
                                  leading: const Icon(Icons.payments),
                                  onTap: () => {
                                        setState(() {
                                          debts.remove(debts[index]);
                                        })
                                      },
                                  title: Text(debt.title),
                                  subtitle: Text(debt.payment.toString()),
                                  trailing: Text(debt.debt.toString())),
                            ),
                          );
                        }),
                  )
              ],
            ),
          )
        ]);
  }
}
