import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/commons/functions/net_worth_data.dart';
import 'package:fire_wealth_flow/screen/debts/i18n/debts_key_words.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../commons/constants/dialog_constants.dart';
import '../../../commons/dialogs/about/about_networth.dart';
import '../../../commons/dialogs/asset_dialog.dart';
import '../../../commons/utils/math_utils.dart';
import '../../../commons/widgets/coming_soon.dart';
import '../../debts/i18n/localizations.dart';
import '../../expenses/screen_state/expense_state.dart';
import '../../main_screen/screen_data_model/user_settings.dart';
import '../i18n/key_words.dart';
import '../i18n/localizations.dart';
import '../screen_data_model/asset.dart';
import '../screen_state/asset_state.dart';

class NetWorth extends StatefulWidget {
  const NetWorth({super.key});

  @override
  State<NetWorth> createState() => _NetWorth();
}

class _NetWorth extends State<NetWorth> {
  @override
  Widget build(BuildContext context) {
    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? bodySmall = Theme.of(context).textTheme.bodyMedium;
    TextStyle? titleSmall = Theme.of(context).textTheme.titleSmall;
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    var localizations = NetWorthLocalizations.of(context)!;
    var debtLocalizations = DebtManagementLocalizations.of(context)!;

    return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
      return Consumer<AssetState>(builder: (context, assetState, _) {
        return Consumer<IncomeExpensesState>(builder: (context, incomeExpensesState, _) {
          assetState.withUser(fireAuthState.userId ?? '');
          UserSettings userSettings = fireAuthState.userSettings ??
              UserSettings(
                  userId: fireAuthState.userId ?? '',
                  activeIncome: '0',
                  passiveIncome: '0',
                  monthlyExpenses: '0',
                  debts: []);
          NetWorthData netWorthData = NetWorthData(incomeExpensesState, userSettings, assetState, debtLocalizations);
          String currency = netWorthData.currency;

          return ScrollableScaffold(
            title: FittedBox(fit:BoxFit.scaleDown, child: Text(localizations.translate(NetWorthKeyWords.netWorthScreenTitle), style: appBarTitleStyle)),
            headerWidget: Container(
              color: Theme.of(context).primaryColor,
              child: RoundedRectangularButton(
                label: Text(localizations.translate(NetWorthKeyWords.addWealth)),
                action: () {
                  manageAssets(context, Asset.empty(), fireAuthState, false);
                },
                icon: const Icon(Icons.add),
              ),
            ),
            leading: PopupMenuButton(
                icon: const Icon(Icons.info_outline),
                onSelected: (String choice) {
                  handleChoice(context, choice);
                },
                itemBuilder: (BuildContext context) {
                  return {DialogConstants.aboutNetWorth}
                      .map((String choice) {
                    return PopupMenuItem<String>(value: choice, child: Text(localizations.translate(choice)));
                  }).toList();
                }),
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
                      firstText: localizations.translate(NetWorthKeyWords.totalAssetValue),
                      firstValue: "${numberFormatter.format(netWorthData.totalGrossValue)} $currency",
                      secondText: localizations.translate(NetWorthKeyWords.totalNetWorth),
                      secondValue: "${numberFormatter.format(netWorthData.totalNetValue)} $currency"),
                ),
              ])),
              IncomeExpenseChart(
                pieChartSectionData: [
                  PieChartSectionData(
                      color: Colors.purple,
                      value: netWorthData.incomePercentage,
                      title: debtLocalizations.translate(DebtKeyWords.income),
                      titleStyle: titleSmall,
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.blue,
                      value: netWorthData.savingsPercentage,
                      title: debtLocalizations.translate(DebtKeyWords.savings),
                      titleStyle: titleSmall,
                      radius: 20.00)
                ],
                pieChartSectionDetails: [
                  ChartDetail(color: Colors.purple, text: debtLocalizations.translate(DebtKeyWords.income), isSquare: false),
                  ChartDetail(color: Colors.blue, text: debtLocalizations.translate(DebtKeyWords.savings), isSquare: false),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: Column(
                  children: [
                    SubcategoryProgressIndicator(
                        description: Text(debtLocalizations.translate(DebtKeyWords.income), style: bodySmall),
                        percentage: Text("${netWorthData.incomePercentage} %", style: bodySmall),
                        percentageValue: netWorthData.incomePercentage / 100,
                        gapSize: 50,
                        color: Colors.purple),
                    SubcategoryProgressIndicator(
                        description: Text(debtLocalizations.translate(DebtKeyWords.savings), style: bodySmall),
                        percentage: Text("${netWorthData.savingsPercentage} %", style: bodySmall),
                        percentageValue: netWorthData.savingsPercentage / 100,
                        gapSize: 50,
                        color: Colors.blue)
                  ],
                ),
              ),
              IncomeExpenseListView(
                modelType: InvestmentModel.type,
                investmentModels: buildInvestmentModel(netWorthData, currency, localizations, fireAuthState),
                itemColor: Theme.of(context).cardColor,
                elevation: 10,
                margin: 10,
              ),
            ],
          );
        });
      });
    });
  }

  List<InvestmentModel> buildInvestmentModel(
      NetWorthData netWorthData, String currency, NetWorthLocalizations localizations, FireAuthState fireAuthState) {
    List<InvestmentModel> investmentModel = [];
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? labelMedium = Theme.of(context).textTheme.labelMedium;

    for (Asset asset in netWorthData.allAssets) {
      investmentModel.add(InvestmentModel(
          action: () {
            asset.uuid == asset.createdBy ? null : manageAssets(context, asset, fireAuthState, true);
          },
          titleStyle: headlineSmall,
          detailsStyle: labelMedium,
          itemTitle: asset.title,
          itemDetailsLine1: "${localizations.translate(NetWorthKeyWords.assetValue)} ${numberFormatter.format(asset.value)} $currency",
          itemDetailsLine2:
              "${localizations.translate(NetWorthKeyWords.assetMonthlyIncome)} ${numberFormatter.format(asset.monthlyIncome)} $currency"));
    }

    return investmentModel;
  }
}

void handleChoice(BuildContext context, String choice) {
  switch (choice) {
    case DialogConstants.aboutNetWorth:
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return const AboutNetworth();
        },
      );
      break;
    default:
  }
}


void deleteAsset(Asset asset, AssetState assetState) {
  assetState.delete(asset);
}

Future<void> manageAssets(BuildContext context, Asset asset, FireAuthState fireAuthState, bool isEditMode) {
  final localizations = NetWorthLocalizations.of(context)!;
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();
  final String userId = fireAuthState.userId ?? '';

  return showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(localizations.translate(NetWorthKeyWords.addAssetDialog)),
        content: SingleChildScrollView(
          child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [buildAssetDialog(localizations, formKey, asset)])),
        ),
        actions: [
          Row(
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(localizations.translate(NetWorthKeyWords.cancel)),
              ),
              if (isEditMode)
                Consumer<AssetState>(builder: (context, assetState, _) {
                  return TextButton(
                    onPressed: () {
                      deleteAsset(asset, assetState);
                      Navigator.pop(context);
                    },
                    child: Text(localizations.translate(NetWorthKeyWords.delete)),
                  );
                }),
              Consumer<AssetState>(builder: (context, assetState, _) {
                return TextButton(
                  onPressed: () {
                    if (formKey.currentState!.saveAndValidate()) {
                      Map<String, dynamic> data = formKey.currentState!.value;

                      Asset newAsset = Asset(
                          title: data['title'],
                          createdBy: userId,
                          value: double.parse(data['value']),
                          monthlyIncome: double.parse(data['monthlyIncome']),
                          uuid: isEditMode ? asset.uuid : const Uuid().v4(),
                          createdAt: DateTime.now());

                      if (newAsset != Asset.empty()) {
                        isEditMode ? assetState.update(newAsset) : assetState.create(newAsset);
                      }

                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEditMode ? localizations.translate(NetWorthKeyWords.edit) : localizations.translate(NetWorthKeyWords.add)),
                );
              }),
            ],
          )
        ],
      );
    },
  );
}
