import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../commons/constants/dialog_constants.dart';
import '../../../commons/dialogs/about/about_investments.dart';
import '../../../commons/dialogs/investment_dialog.dart';
import '../../../commons/functions/investments_data.dart';
import '../../../commons/utils/math_utils.dart';
import '../../../commons/widgets/coming_soon.dart';
import '../i18n/investments_key_words.dart';
import '../i18n/localizations.dart';
import '../screen_data_model/investment.dart';
import '../screen_state/investment_state.dart';

class Investments extends StatefulWidget {
  const Investments({super.key});

  @override
  State<Investments> createState() => _Investments();
}

class _Investments extends State<Investments> {
  InvestmentsData summariseInvestments = InvestmentsData();
  List<Investment> investments = [];

  @override
  Widget build(BuildContext context) {
    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? bodySmall = Theme.of(context).textTheme.bodyMedium;
    TextStyle? titleSmall = Theme.of(context).textTheme.titleSmall;

    var localizations = InvestmentsManagementLocalizations.of(context)!;
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
      return Consumer<InvestmentState>(builder: (context, investmentState, _) {
        investments = investmentState.investments
            .where((element) => element.createdBy == fireAuthState.userId)
            .toList();

        summariseInvestments.summarize(investments);

        return ScrollableScaffold(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
                localizations.translate(
                    InvestmentsKeyWords.investmentManagementScreenTitle),
                style: appBarTitleStyle),
          ),
          leading: PopupMenuButton(
              icon: const Icon(Icons.info_outline),
              onSelected: (String choice) {
                handleChoice(context, choice);
              },
              itemBuilder: (BuildContext context) {
                return {DialogConstants.aboutInvestments}
                    .map((String choice) {
                  return PopupMenuItem<String>(value: choice, child: Text(localizations.translate(choice)));
                }).toList();
              }),
          headerWidget: Container(
            color: Theme.of(context).primaryColor,
            child: RoundedRectangularButton(
              label: Text(
                  localizations.translate(InvestmentsKeyWords.addInvestment)),
              action: () {
                manageInvestment(
                    context, Investment.empty(), fireAuthState, false);
              },
              icon: const Icon(Icons.add),
            ),
          ),
          expandedBody: ComingSoon(
              textStyle: headlineSmall
          ),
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
                        firstText: localizations
                            .translate(InvestmentsKeyWords.totalInvested),
                        firstValue:
                        '${numberFormatter.format(investmentState.investments.where((element) => element.createdBy == fireAuthState.userId).map((e) => e.amount).fold(0.0, (previousValue, element) => element + previousValue))}'
                            ' ${localizations.translate(InvestmentsKeyWords.currency)}',
                        secondText:
                        localizations.translate(InvestmentsKeyWords.currentValue),
                        secondValue:
                        '${numberFormatter.format(investmentState.investments.where((element) => element.createdBy == fireAuthState.userId).map((e) => e.reselValue).fold(0.0, (previousValue, element) => element + previousValue))}'
                            ' ${localizations.translate(InvestmentsKeyWords.currency)}'),
                  ),
              IncomeExpenseChart(
                margins: 20,
                pieChartSectionData: [
                  PieChartSectionData(
                      color: Colors.purple,
                      value:
                          twoDigitsDouble(summariseInvestments.stockPercentage),
                      title: localizations.translate(InvestmentsKeyWords.stock),
                      titleStyle: titleSmall,
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.blue,
                      value: twoDigitsDouble(
                          summariseInvestments.cryptoPercentage),
                      title:
                          localizations.translate(InvestmentsKeyWords.crypto),
                      titleStyle: titleSmall,
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.amber,
                      value: twoDigitsDouble(
                          summariseInvestments.realEstatePercentage),
                      title: localizations
                          .translate(InvestmentsKeyWords.realEstate),
                      titleStyle: titleSmall,
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.grey,
                      value: twoDigitsDouble(
                          summariseInvestments.othersPercentage),
                      title: localizations.translate(InvestmentsKeyWords.other),
                      titleStyle: titleSmall,
                      radius: 20.00)
                ],
                pieChartSectionDetails: [
                  ChartDetail(
                      color: Colors.purple,
                      text: localizations.translate(InvestmentsKeyWords.stock),
                      isSquare: false),
                  ChartDetail(
                      color: Colors.blue,
                      text: localizations.translate(InvestmentsKeyWords.crypto),
                      isSquare: false),
                  ChartDetail(
                      color: Colors.orange,
                      text: localizations
                          .translate(InvestmentsKeyWords.realEstate),
                      isSquare: false),
                  ChartDetail(
                      color: Colors.grey,
                      text: localizations.translate(InvestmentsKeyWords.other),
                      isSquare: false),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: Column(
                  children: [
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations.translate(InvestmentsKeyWords.stock),
                            style: bodySmall),
                        percentage: Text(
                            "${twoDigitsDouble(summariseInvestments.stockPercentage)} %",
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseInvestments.stockPercentage/100),
                        gapSize: 50,
                        color: Colors.purple),
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations.translate(InvestmentsKeyWords.crypto),
                            style: bodySmall),
                        percentage: Text(
                            "${twoDigitsDouble(summariseInvestments.cryptoPercentage)} %",
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseInvestments.cryptoPercentage/100),
                        gapSize: 50,
                        color: Colors.blue),
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations
                                .translate(InvestmentsKeyWords.realEstate),
                            style: bodySmall),
                        percentage: Text(
                            "${twoDigitsDouble(summariseInvestments.realEstatePercentage)} %",
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseInvestments.realEstatePercentage/100),
                        gapSize: 50,
                        color: Colors.orange),
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations.translate(InvestmentsKeyWords.other),
                            style: bodySmall),
                        percentage: Text(
                            "${twoDigitsDouble(summariseInvestments.othersPercentage)} %",
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseInvestments.othersPercentage/100),
                        gapSize: 50,
                        color: Colors.grey)
                  ],
                ),
              ),
              IncomeExpenseListView(
                modelType: InvestmentModel.type,
                investmentModels: buildInvestmentModel(
                    context, investmentState, fireAuthState, localizations),
                itemColor: Theme.of(context).cardColor,
                elevation: 10,
                margin: 10,
              )
            ]))
          ],
        );
      });
    });
  }

  void handleChoice(BuildContext context, String choice) {
    switch (choice) {
      case DialogConstants.aboutInvestments:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const AboutInvestment();
          },
        );
        break;
      default:
    }
  }

  List<InvestmentModel> buildInvestmentModel(
      BuildContext context,
      InvestmentState investmentState,
      FireAuthState fireAuthState,
      InvestmentsManagementLocalizations localizations) {
    List<InvestmentModel> investmentModel = [];
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? labelMedium = Theme.of(context).textTheme.labelMedium;

    List<Investment> investments = investmentState.investments;
    for (Investment investment in investments) {
      double potentialGain = (investment.amount * 0.07) / 12;
      investmentModel.add(InvestmentModel(
          action: () {
            manageInvestment(context, investment, fireAuthState, true);
          },
          itemTitle: investment.instrumentName,
          itemDetailsLine1:
              '${localizations.translate(InvestmentsKeyWords.investedInitially)}  ${numberFormatter.format(investment.amount)} ${localizations.translate(InvestmentsKeyWords.currency)}',
          itemDetailsLine2:
              "${localizations.translate(InvestmentsKeyWords.potentialGain)}  ${numberFormatter.format(potentialGain)} ${localizations.translate(InvestmentsKeyWords.currency)}",
          titleStyle: headlineSmall,
          detailsStyle: labelMedium));
    }

    return investmentModel;
  }

  void deleteInvestment(
      Investment investment, InvestmentState investmentState) {
    investmentState.delete(investment);
    setState(() {
      // Update pie chart
    });
  }

  Future<void> manageInvestment(BuildContext context, Investment investment,
      FireAuthState fireAuthState, bool isEditMode) {
    final localizations = InvestmentsManagementLocalizations.of(context)!;
    final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
              localizations.translate(InvestmentsKeyWords.addInvestmentDialog)),
          content: SingleChildScrollView(
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      buildInvestmentDialog(localizations, formKey, investment)
                    ])),
          ),
          actions: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(localizations.translate(InvestmentsKeyWords.cancel)),
                ),
                if (isEditMode)
                  Consumer<InvestmentState>(builder: (context, investmentState, _) {
                    return TextButton(
                      onPressed: () {
                        deleteInvestment(investment, investmentState);
                        Navigator.pop(context);
                      },
                      child:
                      Text(localizations.translate(InvestmentsKeyWords.delete)),
                    );
                  }),
                Consumer<InvestmentState>(builder: (context, investmentState, _) {
                  return TextButton(
                    onPressed: () {
                      if (formKey.currentState!.saveAndValidate()) {
                        Map<String, dynamic> data = formKey.currentState!.value;

                        Investment newInvestment = Investment(
                            createdBy: fireAuthState.userId!,
                            uuid: isEditMode ? investment.uuid : const Uuid().v4(),
                            type: InvestmentType.values.firstWhere(
                                    (element) => element.name == data['type']),
                            amount: double.parse(data['amount']),
                            reselValue: double.parse(data['reselValue']),
                            instrumentName: data['instrumentName'],
                            createdAt: DateTime.now());

                        if (newInvestment != Investment.empty()) {
                          isEditMode
                              ? investmentState.update(newInvestment)
                              : investmentState.create(newInvestment);
                        }

                        Navigator.pop(context);
                      }
                    },
                    child: Text(isEditMode
                        ? localizations.translate(InvestmentsKeyWords.edit)
                        : localizations.translate(InvestmentsKeyWords.add)),
                  );
                }),
              ],
            )
          ],
        );
      },
    );
  }
}
