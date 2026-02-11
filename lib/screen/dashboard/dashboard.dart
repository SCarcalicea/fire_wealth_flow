import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/commons/constants/dialog_constants.dart';
import 'package:fire_wealth_flow/commons/dialogs/debt_payoff/payoff_profit_dialog.dart';
import 'package:fire_wealth_flow/commons/dialogs/how_much_car/how_much_car_dialog.dart';
import 'package:fire_wealth_flow/commons/dialogs/how_much_house/how_much_house_dialog.dart';
import 'package:fire_wealth_flow/commons/dialogs/time_till_fire/time_till_fire_dialog.dart';
import 'package:fire_wealth_flow/commons/functions/fire_progress_indicator_data.dart';
import 'package:fire_wealth_flow/screen/dashboard/top_left_menu_i18n/top_left_menu_localizations.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/investments_key_words.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/investments/screen_state/investment_state.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_data_model/user_settings.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../commons/functions/net_worth_data.dart';
import '../../commons/widgets/coming_soon.dart';
import '../../commons/widgets/user_profile_action.dart';
import '../debts/i18n/debts_key_words.dart';
import '../debts/i18n/localizations.dart';
import '../expenses/i18n/expenses_key_words.dart';
import '../main_screen/i18n/main_screen_key_words.dart';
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
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
      return Consumer<AssetState>(builder: (context, assetState, _) {
        return Consumer<InvestmentState>(builder: (context, investmentState, _) {
          return Consumer<IncomeExpensesState>(builder: (context, incomeExpensesState, _) {
            var localizations = DebtManagementLocalizations.of(context)!;
            var mainScreenLocalization = MainScreenLocalizations.of(context)!;
            var netWorthLocalizations = NetWorthLocalizations.of(context)!;
            var investmentLocalizations = InvestmentsManagementLocalizations.of(context)!;
            var incomeExpensesLocalizations = IncomeExpensesLocalizations.of(context)!;
            var topLeftMenuLocalizations = TopLeftMenuLocalizations.of(context)!;

            String userId = fireAuthState.userId!;
            final InvestmentState scopedInvestmentState =
                investmentState.withUser(userId);
            UserSettings userSettings = fireAuthState.userSettings ??
                UserSettings(
                    userId: userId,
                    activeIncome: '0',
                    passiveIncome: '0',
                    monthlyExpenses: '0',
                    debts: []);
            NetWorthData netWorthData = NetWorthData(incomeExpensesState, userSettings, assetState, localizations);
            FireProgressCalculator fireProgressCalculator = FireProgressCalculator(userSettings, netWorthData);
            double fireProgressValue = fireProgressCalculator.progressPercentage;
            int firePercentage = (fireProgressValue * 100).floor();

            String currency = localizations.translate(DebtKeyWords.currency);
            List<FinancialTransaction> transactions = incomeExpensesState.transactions.where((element) => element.userId == userId).toList();

            final DateTime now = DateTime.now();
            final DateTime windowStart = DateTime(now.year, now.month - 5, 1);
            final Stream<List<FinancialTransaction>> recentTransactionsStream =
                FirebaseFirestore.instance
                    .collection('transaction')
                    .where('userId', isEqualTo: userId)
                    .where('date', isGreaterThanOrEqualTo: windowStart)
                    .where('date', isLessThanOrEqualTo: now)
                    .snapshots()
                    .map((snapshot) => snapshot.docs
                        .map((doc) =>
                            FinancialTransaction.fromMap(doc.data()))
                        .toList());
            final AssetState scopedAssetState = assetState.withUser(userId);
            final double assetIncome = scopedAssetState.asset
                .fold(0.0, (sum, asset) => sum + asset.monthlyIncome);
            final double investmentPotentialIncome = scopedInvestmentState.investments
                .fold(0.0,
                    (sum, investment) => sum + (investment.amount * 0.07) / 12);
            final double debtIncome = userSettings.debts
                .fold(0.0, (sum, debt) => sum + debt.income);
            final double monthlyPassiveIncome =
                assetIncome + debtIncome + investmentPotentialIncome;

            return ScrollableScaffold(
                title: FittedBox(
                    fit: BoxFit.scaleDown, child: Text(mainScreenLocalization.translate(MainScreenKeyWords.dashboard), style: appBarTitleStyle)),
                actions: const [UserProfileAction()],
                leading: PopupMenuButton(
                    icon: const Icon(Icons.menu),
                    onSelected: (String choice) {
                      handleChoice(context, choice);
                    },
                    itemBuilder: (BuildContext context) {
                      return {
                        DialogConstants.timeTillFire,
                        DialogConstants.howMuchCar,
                        DialogConstants.howMuchHouse,
                        DialogConstants.howMuchCanISave}
                          .map((String choice) {
                        return PopupMenuItem<String>(value: choice, child: Text(topLeftMenuLocalizations.translate(choice)));
                      }).toList();
                    }),
                expandedBody: ComingSoon(textStyle: headlineSmall),
                body: [
                  Center(
                      child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Text('${mainScreenLocalization.translate(MainScreenKeyWords.welcome)} ${fireAuthState.userName ?? ' '}', style: welcomeStyle),
                        StreamBuilder<List<FinancialTransaction>>(
                          stream: recentTransactionsStream,
                          builder: (context, snapshot) {
                            final recentTransactions = snapshot.data ?? [];
                            final incomeTransactions = recentTransactions
                                .where((transaction) =>
                                    transaction.type == TransactionType.income &&
                                    transaction.incomeType ==
                                        IncomeType.active)
                                .toList();
                            final double totalIncome = incomeTransactions.fold(
                                0.0, (sum, transaction) => sum + transaction.amount);
                            final int monthsWithIncome = incomeTransactions
                                .map((transaction) =>
                                    '${transaction.date.year}-${transaction.date.month}')
                                .toSet()
                                .length;
                            final double monthlyIncome = monthsWithIncome == 0
                                ? 0
                                : totalIncome / monthsWithIncome;
                            return OverallSummary(
                              currentBalance:
                                  '${numberFormatter.format(monthlyIncome)} $currency',
                              fireAmount:
                                  '${numberFormatter.format(fireProgressCalculator.estimatedInvestmentsForFIRE)} $currency',
                              netWorth:
                                  '${numberFormatter.format(monthlyPassiveIncome)} $currency',
                              currency: '',
                              currentBalanceLabel: mainScreenLocalization
                                  .translate(MainScreenKeyWords.monthlyIncome),
                              fireAmountLabel: mainScreenLocalization
                                  .translate(MainScreenKeyWords.fireNumber),
                              netWorthLabel: mainScreenLocalization
                                  .translate(MainScreenKeyWords.passiveIncome),
                              labelStyle: labelMedium,
                              valueStyle: headlineSmall,
                            );
                          },
                        ),
                        Container(
                          margin: const EdgeInsets.only(left: 20, right: 20),
                          child: Card(
                            surfaceTintColor: Theme.of(context).cardColor,
                            elevation: 10,
                            child: FireProgressIndicator(
                                progressPercentageText:
                                    "${mainScreenLocalization.translate(MainScreenKeyWords.progressIndicatorText)} $firePercentage%",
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
                                currency: '',
                                value: '${numberFormatter.format(scopedInvestmentState.investments
                                    .map((e) => e.amount)
                                    .fold(0.0, (previousValue, element) => element + previousValue))} $currency',
                                elevation: 10),
                            CategorySummary(
                                labelStyle: labelMedium,
                                valueStyle: headlineSmall,
                                icon: const Icon(Icons.attach_money),
                                labelText: incomeExpensesLocalizations.translate(ExpensesKeyWords.expense),
                                currency: '',
                                value: '${numberFormatter.format(transactions
                                    .where((element) => element.type == TransactionType.expense)
                                    .map((element) => element.amount)
                                    .fold(0.0, (previousValue, element) => previousValue + element))} $currency',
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
                                currency: '',
                                value: '${numberFormatter.format(netWorthData.totalGrossValue)} $currency',
                                elevation: 10),
                            CategorySummary(
                                labelStyle: labelMedium,
                                valueStyle: headlineSmall,
                                icon: const Icon(Icons.money_off),
                                labelText: localizations.translate(DebtKeyWords.debtManagementScreenTitle),
                                currency: '',
                                value: '${numberFormatter.format(
                                    userSettings.debts.map((element) => element.debt).fold(0.0, (previousValue, element) => previousValue + element))} $currency',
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

  void handleChoice(BuildContext context, String choice) {
    switch (choice) {
      case DialogConstants.timeTillFire:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const TimeTillFireDialog();
          },
        );
        break;
      case DialogConstants.howMuchCar:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const HowMuchCarDialog();
          },
        );
        break;
      case DialogConstants.howMuchHouse:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const HowMuchHouseDialog();
          },
        );
        break;
      case DialogConstants.howMuchCanISave:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const DebtPayoffProfitDialog();
          },
        );
        break;
      default:
    }
  }
}
