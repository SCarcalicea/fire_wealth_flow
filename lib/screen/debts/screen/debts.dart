import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/commons/dialogs/about/about_debts.dart';
import 'package:fire_wealth_flow/commons/functions/debts_data.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../commons/constants/dialog_constants.dart';
import '../../../commons/dialogs/debt_dialog.dart';
import '../../../commons/utils/math_utils.dart';
import '../../../commons/widgets/coming_soon.dart';
import '../../debts/i18n/debts_key_words.dart';
import '../../main_screen/i18n/localizations.dart';
import '../../main_screen/i18n/main_screen_key_words.dart';
import '../../main_screen/screen_data_model/user_settings.dart';
import '../i18n/localizations.dart';
import '../screen_data_model/debt.dart';

class Debts extends StatefulWidget {
  const Debts({super.key});

  @override
  State<Debts> createState() => _Debts();
}

class _Debts extends State<Debts> {
  @override
  Widget build(BuildContext context) {
    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? bodySmall = Theme.of(context).textTheme.bodyMedium;
    TextStyle? titleSmall = Theme.of(context).textTheme.titleSmall;
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
      return Consumer<IncomeExpensesState>(
          builder: (context, incomeExpensesState, _) {
        var localizations = DebtManagementLocalizations.of(context)!;

        UserSettings userInitialSettings = fireAuthState.userSettings ??
            UserSettings(
                userId: fireAuthState.userId ?? '',
                activeIncome: '0',
                passiveIncome: '0',
                monthlyExpenses: '0',
                debts: []);
        DebtsData debtsData =
            DebtsData(incomeExpensesState, userInitialSettings, localizations);

        double debtPercentageOfIncome = debtsData.debtPercentageOfIncome;
        double incomePercentage = debtsData.incomePercentage;
        String currency = debtsData.currency;

        return ScrollableScaffold(
          title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                  localizations
                      .translate(DebtKeyWords.debtManagementScreenTitle),
                  style: appBarTitleStyle)),
          headerWidget: Container(
            color: Theme.of(context).primaryColor,
            child: RoundedRectangularButton(
              icon: const Icon(Icons.add),
              action: () {
                manageDebt(context, Debt.empty(), fireAuthState, false);
              },
              label: Text(localizations.translate(DebtKeyWords.addDebt)),
            ),
          ),
          leading: PopupMenuButton(
              icon: const Icon(Icons.info_outline),
              onSelected: (String choice) {
                handleChoice(context, choice);
              },
              itemBuilder: (BuildContext context) {
                return {DialogConstants.aboutDebts}.map((String choice) {
                  return PopupMenuItem<String>(
                      value: choice,
                      child: Text(localizations.translate(choice)));
                }).toList();
              }),
          expandedBody: ComingSoon(textStyle: headlineSmall),
          body: [
            SingleChildScrollView(
                child: Column(children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: InvestmentExpenseSummary(
                  textStyle: bodySmall,
                  valueStyle: headlineSmall,
                  gapSize: 80,
                  topMargin: 0,
                  firstText:
                      localizations.translate(DebtKeyWords.totalDebtTitle),
                  firstValue:
                      '${numberFormatter.format(userInitialSettings.debts.map((element) => element.debt).fold(0.0, (previousValue, element) => previousValue + element))} $currency',
                  secondText: localizations
                      .translate(DebtKeyWords.totalMonthlyPaymentTitle),
                  secondValue:
                      '${numberFormatter.format(userInitialSettings.debts.map((element) => element.payment).fold(0.0, (previousValue, element) => previousValue + element))} $currency',
                ),
              )
            ])),
            IncomeExpenseChart(
              pieChartSectionData: [
                PieChartSectionData(
                    color: Colors.purple,
                    value: incomePercentage,
                    title: localizations.translate(DebtKeyWords.income),
                    titleStyle: titleSmall,
                    radius: 20.00),
                PieChartSectionData(
                    color: Colors.blueAccent,
                    value: debtPercentageOfIncome,
                    title: localizations.translate(DebtKeyWords.debt),
                    titleStyle: titleSmall,
                    radius: 20.00)
              ],
              pieChartSectionDetails: [
                ChartDetail(
                    color: Colors.purple,
                    text: localizations.translate(DebtKeyWords.income),
                    isSquare: false),
                ChartDetail(
                    color: Colors.blueAccent,
                    text: localizations.translate(DebtKeyWords.debt),
                    isSquare: false),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 20, left: 20),
              child: Column(
                children: [
                  SubcategoryProgressIndicator(
                      description: Text(
                          localizations.translate(DebtKeyWords.income),
                          style: bodySmall),
                      percentage: Text(
                          "${incomePercentage.toStringAsFixed(2)} %",
                          style: bodySmall),
                      percentageValue: incomePercentage / 100,
                      gapSize: 50,
                      color: Colors.purple),
                  SubcategoryProgressIndicator(
                      description: Text(
                          localizations.translate(DebtKeyWords.debt),
                          style: bodySmall),
                      percentage: Text(
                          "${debtPercentageOfIncome.toStringAsFixed(2)} %",
                          style: bodySmall),
                      percentageValue: debtPercentageOfIncome / 100,
                      gapSize: 50,
                      color: Colors.blueAccent),
                ],
              ),
            ),
            IncomeExpenseListView(
              modelType: InvestmentModel.type,
              investmentModels: buildDebtListItems(
                  userInitialSettings, localizations, currency, fireAuthState),
              itemColor: Theme.of(context).cardColor,
              elevation: 10,
              margin: 10,
            )
          ],
        );
      });
    });
  }

  List<InvestmentModel> buildDebtListItems(
      UserSettings userSettings,
      DebtManagementLocalizations localizations,
      String currency,
      FireAuthState fireAuthState) {
    List<InvestmentModel> investmentModel = [];
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? labelMedium = Theme.of(context).textTheme.labelMedium;
    TextStyle? labelMediumGreen =
        labelMedium?.copyWith(color: Colors.green, fontWeight: FontWeight.bold);
    TextStyle? labelMediumRed =
        labelMedium?.copyWith(color: Colors.red, fontWeight: FontWeight.bold);

    for (Debt debt in userSettings.debts) {
      double debtEffectiveness = debt.debtReselValue - debt.debt;
      TextStyle? detailsStyle =
          debtEffectiveness < 0 ? labelMediumRed : labelMediumGreen;

      investmentModel.add(InvestmentModel(
          titleStyle: headlineSmall,
          detailsStyle: detailsStyle,
          itemTitle: debt.title,
          action: () {
            manageDebt(context, debt, fireAuthState, true);
          },
          itemDetailsLine1:
              "${localizations.translate(DebtKeyWords.effectiveness)}: ${numberFormatter.format(debtEffectiveness)} $currency",
          itemDetailsLine2:
              "${localizations.translate(DebtKeyWords.totalValueHint)}: ${numberFormatter.format(debt.debtReselValue)} $currency"));
    }

    return investmentModel;
  }
}

void handleChoice(BuildContext context, String choice) {
  switch (choice) {
    case DialogConstants.aboutDebts:
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return const AboutDebts();
        },
      );
      break;
    default:
  }
}

Future<void> manageDebt(BuildContext context, Debt debt,
    FireAuthState fireAuthState, bool isEditMode) {
  final localizations = MainScreenLocalizations.of(context)!;
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  UserSettings userSettings = fireAuthState.userSettings ??
      UserSettings(
          userId: fireAuthState.userId ?? '',
          activeIncome: '0',
          passiveIncome: '0',
          monthlyExpenses: '0',
          debts: []);

  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(
            localizations.translate(MainScreenKeyWords.addDebtDialogTitle)),
        content: SingleChildScrollView(
          child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [buildDebtDialog(localizations, formKey, debt)])),
        ),
        actions: [
          Row(
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(localizations.translate(MainScreenKeyWords.cancel)),
              ),
              if (isEditMode)
                TextButton(
                  onPressed: () {
                    userSettings.debts.remove(debt);
                    if (fireAuthState.userSettings == null) {
                      fireAuthState.create(userSettings);
                    } else {
                      fireAuthState.update(userSettings);
                    }
                    Navigator.pop(context);
                  },
                  child:
                      Text(localizations.translate(MainScreenKeyWords.delete)),
                ),
              TextButton(
                onPressed: () {
                  if (formKey.currentState!.saveAndValidate()) {
                    Map<String, dynamic> data = formKey.currentState!.value;
                    Debt editedDebt = Debt(
                        title: data['title'],
                        debt: double.parse(data['debt']),
                        income: double.parse(data['income']),
                        payment: double.parse(data['payment']),
                        period: int.parse(data['period']),
                        yield: double.parse(data['yield']),
                        debtReselValue: double.parse(data['debtReselValue']),
                        createdAt: DateTime.now());

                    userSettings.debts.remove(debt);
                    userSettings.debts.add(editedDebt);
                    if (fireAuthState.userSettings == null) {
                      fireAuthState.create(userSettings);
                    } else {
                      fireAuthState.update(userSettings);
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(isEditMode
                    ? localizations.translate(MainScreenKeyWords.update)
                    : localizations.translate(MainScreenKeyWords.add)),
              ),
            ],
          )
        ],
      );
    },
  );
}
