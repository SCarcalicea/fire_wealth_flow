import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/commons/functions/fire_progress_indicator_data.dart';
import 'package:fire_wealth_flow/commons/functions/math_utils.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/state.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/key_words.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/investments/screen_state/investment_state.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_data_model/user_settings.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../commons/functions/net_worth_data.dart';
import '../../commons/widgets/user_profile_action.dart';
import '../debts/i18n/key_words.dart';
import '../debts/i18n/localizations.dart';
import '../expenses/i18n/key_words.dart' as expenses_key_words;
import '../main_screen/i18n/key_words.dart' as main_screen_key_words;
import '../expenses/screen_data_model/transaction.dart';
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
        return Consumer<InvestmentState>(builder: (context, investmentState, _) {
          return Consumer<IncomeExpensesState>(builder: (context, incomeExpensesState, _) {
            UserSettings userSettings = fireAuthState.userSettings!;
            FireProgressCalculator fireProgressCalculator = FireProgressCalculator(userSettings);
            double fireProgressValue = fireProgressCalculator.progressPercentage;
            int firePercentage = (fireProgressValue * 100).floor();

            var localizations = DebtManagementLocalizations.of(context)!;
            var mainScreenLocalization = MainScreenLocalizations.of(context)!;
            var netWorthLocalizations = NetWorthLocalizations.of(context)!;
            var investmentLocalizations = InvestmentsManagementLocalizations.of(context)!;
            var incomeExpensesLocalizations = IncomeExpensesLocalizations.of(context)!;

            String currency = localizations.translate(DebtKeyWords.currency);
            String userId = fireAuthState.userId!;
            List<FinancialTransaction> transactions = incomeExpensesState
                .transactions
                .where((element) => element.userId == userId)
                .toList();

            NetWorthData netWorthData = NetWorthData(incomeExpensesState, fireAuthState.userSettings!, assetState);
            double monthlyIncome = double.parse(userSettings.activeIncome) + double.parse(userSettings.passiveIncome);

            double passiveIncome = double.parse(userSettings.passiveIncome);
            double passiveIncomeFromDebt =
                userSettings.debts.fold(0.0, (value, element) => value + element.income);
            double totalPassiveIncome = passiveIncomeFromDebt + passiveIncome;

            return ScrollableScaffold(title: Text("DASHBOARD", style: appBarTitleStyle), actions: const [
              UserProfileAction()
            ], body: [
              Center(
                  child: SingleChildScrollView(
                child: Column(
                  children: [
                    Text('${mainScreenLocalization.translate(main_screen_key_words.KeyWords.welcome)} ${fireAuthState.userName ?? ' '}', style: welcomeStyle),
                    OverallSummary(
                      currentBalance: getCompactFormatter().format(monthlyIncome),
                      fireAmount: getCompactFormatter().format(fireProgressCalculator.estimatedInvestmentsForFIRE),
                      netWorth: getCompactFormatter().format(totalPassiveIncome),
                      currency: '${localizations.translate(DebtKeyWords.currency)} ',
                      currentBalanceLabel: mainScreenLocalization.translate(main_screen_key_words.KeyWords.monthlyIncome),
                      fireAmountLabel: mainScreenLocalization.translate(main_screen_key_words.KeyWords.fireNumber),
                      netWorthLabel: mainScreenLocalization.translate(main_screen_key_words.KeyWords.passiveIncome),
                      labelStyle: labelMedium,
                      valueStyle: headlineSmall,
                    ),
                    Container(
                      margin: const EdgeInsets.only(left: 20, right: 20),
                      child: Card(
                        surfaceTintColor: Theme.of(context).cardColor,
                        elevation: 10,
                        child: FireProgressIndicator(
                            progressPercentageText: "${mainScreenLocalization.translate(main_screen_key_words.KeyWords.progressIndicatorText)} $firePercentage%",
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
                            labelText: investmentLocalizations.translate(InvestmentsKeyWords.investmentManagementScreenTitle),
                            currency: "$currency ",
                            value: getCompactFormatter().format(investmentState.investments
                                .where((element) => element.createdBy == fireAuthState.userId)
                                .map((e) => e.amount)
                                .fold(0.0, (previousValue, element) => element + previousValue)),
                            elevation: 10),
                        CategorySummary(
                            labelStyle: labelMedium,
                            valueStyle: headlineSmall,
                            icon: const Icon(Icons.attach_money),
                            labelText: incomeExpensesLocalizations.translate(expenses_key_words.KeyWords.expense),
                            currency: "$currency ",
                            value: getCompactFormatter().format(transactions.where((element) => element.type == TransactionType.expense)
                                .map((element) => element.amount)
                                .fold(0.0, (previousValue, element) => previousValue + element)),
                            elevation: 10)
                      ],
                    ),
                    Row(
                      children: [
                        CategorySummary(
                            labelStyle: labelMedium,
                            valueStyle: headlineSmall,
                            icon: const Icon(Icons.money),
                            labelText: netWorthLocalizations.translate(NetWorthKeyWords.netWorthScreenTitle),
                            currency: "$currency ",
                            value: getCompactFormatter().format(netWorthData.totalNetValue),
                            elevation: 10),
                        CategorySummary(
                            labelStyle: labelMedium,
                            valueStyle: headlineSmall,
                            icon: const Icon(Icons.money_off),
                            labelText: localizations.translate(DebtKeyWords.debtManagementScreenTitle),
                            currency: "$currency ",
                            value: getCompactFormatter().format(
                                userSettings.debts.map((element) => element.debt).fold(0.0, (previousValue, element) => previousValue + element)),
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
    });
  }
}
