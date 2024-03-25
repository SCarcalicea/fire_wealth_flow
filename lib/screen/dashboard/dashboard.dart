import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/commons/functions/fire_progress_indicator_data.dart';
import 'package:fire_wealth_flow/commons/functions/math_utils.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/key_words.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/investments/screen_state/investment_state.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_data_model/user_settings.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../commons/functions/net_worth_data.dart';
import '../../commons/widgets/user_profile_action.dart';
import '../debts/i18n/key_words.dart';
import '../debts/i18n/localizations.dart';
import '../net_worth/i18n/key_words.dart';
import '../net_worth/i18n/localizations.dart';
import '../net_worth/screen_state/asset_state.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _Dashboard();
}

class _Dashboard extends State<Dashboard> {
  @override
  Widget build(BuildContext context) {
    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? welcomeStyle = Theme.of(context).textTheme.headlineSmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.titleMedium;
    TextStyle? labelMedium = Theme.of(context).textTheme.labelMedium;
    TextStyle? progressIndicatorStyle = Theme.of(context).textTheme.titleSmall;

    return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
      return Consumer<AssetState>(builder: (context, assetState, _) {
        return Consumer<InvestmentState>(
            builder: (context, investmentState, _) {

          UserSettings userSettings = fireAuthState.userSettings!;
          FireProgressCalculator fireProgressCalculator =
              FireProgressCalculator(userSettings);
          double fireProgressValue = fireProgressCalculator.progressPercentage;
          int firePercentage = (fireProgressValue * 100).floor();

          var localizations = DebtManagementLocalizations.of(context)!;
          var netWorthLocalizations = NetWorthLocalizations.of(context)!;
          var investmentLocalizations =
              InvestmentsManagementLocalizations.of(context)!;

          String currency = localizations.translate(DebtKeyWords.currency);

          NetWorthData netWorthData =
              NetWorthData(fireAuthState.userSettings!, assetState);

          return ScrollableScaffold(
              title: Text("DASHBOARD", style: appBarTitleStyle),
              actions: const [
                UserProfileAction()
              ],
              body: [
                Center(
                    child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text("Welcome Mr. Carcalicea", style: welcomeStyle),
                      OverallSummary(
                        currentBalance: '0.0',
                        fireAmount: getCompactFormatter().format(
                            fireProgressCalculator.estimatedInvestmentsForFIRE),
                        netWorth: '0.0',
                        currency: "\$",
                        currentBalanceLabel: "CURRENT BALANCE",
                        fireAmountLabel: "F.I.R.E AMOUNT",
                        netWorthLabel: "NET WORTH",
                        labelStyle: labelMedium,
                        valueStyle: headlineSmall,
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 20, right: 20),
                        child: Card(
                          surfaceTintColor: Theme.of(context).cardColor,
                          elevation: 10,
                          child: FireProgressIndicator(
                              progressPercentageText:
                                  "Financial Independence Progress $firePercentage%",
                              financialIndependenceProgress: fireProgressValue,
                              textStyle: progressIndicatorStyle),
                        ),
                      ),
                      Row(
                        children: [
                          CategorySummary(
                              labelStyle: labelMedium,
                              valueStyle: headlineSmall,
                              icon: const Icon(Icons.trending_up),
                              labelText: investmentLocalizations.translate(
                                  InvestmentsKeyWords
                                      .investmentManagementScreenTitle),
                              currency: "$currency ",
                              value: getCompactFormatter().format(investmentState.investments.where((element) => element.createdBy == fireAuthState.userId).map((e) => e.amount).fold(0.0, (previousValue, element) => element + previousValue)),
                              elevation: 10),
                          CategorySummary(
                              labelStyle: labelMedium,
                              valueStyle: headlineSmall,
                              icon: const Icon(Icons.attach_money),
                              labelText: "Expenses",
                              currency: "$currency ",
                              value: '10000.0',
                              elevation: 10)
                        ],
                      ),
                      Row(
                        children: [
                          CategorySummary(
                              labelStyle: labelMedium,
                              valueStyle: headlineSmall,
                              icon: const Icon(Icons.money),
                              labelText: netWorthLocalizations.translate(
                                  NetWorthKeyWords.netWorthScreenTitle),
                              currency: "$currency ",
                              value: getCompactFormatter()
                                  .format(netWorthData.totalNetValue),
                              elevation: 10),
                          CategorySummary(
                              labelStyle: labelMedium,
                              valueStyle: headlineSmall,
                              icon: const Icon(Icons.money_off),
                              labelText: localizations.translate(
                                  DebtKeyWords.debtManagementScreenTitle),
                              currency: "$currency ",
                              value: getCompactFormatter().format(userSettings
                                  .debts
                                  .map((element) => element.debt)
                                  .fold(
                                      0.0,
                                      (previousValue, element) =>
                                          previousValue + element)),
                              elevation: 10)
                        ],
                      )
                    ],
                  ),
                ))
              ]);
        });
      });
    });
  }
}
