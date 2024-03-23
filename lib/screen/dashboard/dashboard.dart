import 'package:fire_core_components/fire_core_components.dart';
import 'package:flutter/material.dart';

import '../../commons/widgets/user_profile_action.dart';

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
                  currentBalance: 10000.0,
                  fireAmount: 1000000.0,
                  netWorth: 1000.0,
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
                            "Financial Independence Progress  80%",
                        financialIndependenceProgress: 0.8,
                        textStyle: progressIndicatorStyle),
                  ),
                ),
                Row(
                  children: [
                    CategorySummary(
                        labelStyle: labelMedium,
                        valueStyle: headlineSmall,
                        icon: const Icon(Icons.trending_up),
                        labelText: "Investments",
                        currency: "\$",
                        value: 10000.0,
                        elevation: 10),
                    CategorySummary(
                        labelStyle: labelMedium,
                        valueStyle: headlineSmall,
                        icon: const Icon(Icons.attach_money),
                        labelText: "Expenses",
                        currency: "\$",
                        value: 10000.0,
                        elevation: 10)
                  ],
                ),
                Row(
                  children: [
                    CategorySummary(
                        labelStyle: labelMedium,
                        valueStyle: headlineSmall,
                        icon: const Icon(Icons.money),
                        labelText: "Net Worth",
                        currency: "\$",
                        value: 10000.0,
                        elevation: 10),
                    CategorySummary(
                        labelStyle: labelMedium,
                        valueStyle: headlineSmall,
                        icon: const Icon(Icons.money_off),
                        labelText: "Debts",
                        currency: "\$",
                        value: 10000.0,
                        elevation: 10)
                  ],
                )
              ],
            ),
          ))
        ]);
  }
}