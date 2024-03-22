import 'package:fire_core_components/fire_core_components.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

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

    return ScrollableScaffold(
      title: Text("DEBTS", style: appBarTitleStyle),
      headerWidget: Container(
        color: Theme.of(context).primaryColor,
        child:
        RoundedRectangularButton(
          label: const Text("Add Debt"),
          action: () {},
          icon: const Icon(Icons.add),
        ),
      ),
      body: [
        SingleChildScrollView(
            child: Column(children: [
              InvestmentExpenseSummary(
                  textStyle: bodySmall,
                  valueStyle: headlineSmall,
                  gapSize: 100,
                  topMargin: 0,
                  firstText: "Total Debt",
                  firstValue: "3.5k \$",
                  secondText: "Monthly Payments",
                  secondValue: "5.2k \$"),
            ])),
        IncomeExpenseChart(
          pieChartSectionData: [
            PieChartSectionData(
                color: Colors.purple,
                value: 70.0,
                title: "INCOME",
                titleStyle: titleSmall,
                radius: 20.00),
            PieChartSectionData(
                color: Colors.blueAccent,
                value: 30.0,
                title: "DEBT",
                titleStyle: titleSmall,
                radius: 20.00)
          ],
          pieChartSectionDetails: const [
            ChartDetail(color: Colors.purple, text: "INCOME", isSquare: false),
            ChartDetail(color: Colors.blueAccent, text: "DEBT", isSquare: false),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 20, left: 20),
          child: Column(
            children: [
              SubcategoryProgressIndicator(
                  description: Text("INCOME", style: bodySmall),
                  percentage: Text("70%", style: bodySmall),
                  percentageValue: 0.7,
                  gapSize: 50,
                  color: Colors.purple),
              SubcategoryProgressIndicator(
                  description: Text("DEBT", style: bodySmall),
                  percentage: Text("30%", style: bodySmall),
                  percentageValue: 0.3,
                  gapSize: 50,
                  color: Colors.blueAccent),
            ],
          ),
        ),
        IncomeExpenseListView(
          modelType: InvestmentModel.type,
          investmentModels: buildInvestmentModel(),
          itemColor: Theme.of(context).cardColor,
          elevation: 10,
          margin: 10,
        )
      ],
    );
  }

  List<InvestmentModel> buildInvestmentModel() {
    List<InvestmentModel> investmentModel = [];

    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? labelMedium = Theme.of(context).textTheme.labelMedium;

    for (int i = 0; i < 5; i++) {
      investmentModel.add(InvestmentModel(
          titleStyle: headlineSmall,
          detailsStyle: labelMedium,
          itemTitle: "Binance",
          itemDetailsLine1: "Initial value: 1.24k \$",
          itemDetailsLine2: "Left to pay: 1.04k \$"));
    }

    return investmentModel;
  }
}