import 'package:fire_core_components/fire_core_components.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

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

    return ScrollableScaffold(
      title: Text("NET WORTH", style: appBarTitleStyle),
      headerWidget: Container(
        color: Theme.of(context).primaryColor,
        child:
        RoundedRectangularButton(
          label: const Text("Add Asset"),
          action: () { },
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
                  firstText: "Net Worth",
                  firstValue: "1M \$",
                  secondText: "Debts",
                  secondValue: "500k \$"),
            ])),
        IncomeExpenseChart(
          pieChartSectionData: [
            PieChartSectionData(
                color: Colors.purple,
                value: 60.0,
                title: "Income",
                titleStyle: titleSmall,
                radius: 20.00),
            PieChartSectionData(
                color: Colors.blue,
                value: 40.0,
                title: "Savings",
                titleStyle: titleSmall,
                radius: 20.00)
          ],
          pieChartSectionDetails: const [
            ChartDetail(color: Colors.purple, text: "Income", isSquare: false),
            ChartDetail(color: Colors.blue, text: "Savings", isSquare: false),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 20, left: 20),
          child: Column(
            children: [
              SubcategoryProgressIndicator(
                  description: Text("Income", style: bodySmall),
                  percentage: Text("60%", style: bodySmall),
                  percentageValue: 0.60,
                  gapSize: 50,
                  color: Colors.purple),
              SubcategoryProgressIndicator(
                  description: Text("Savings", style: bodySmall),
                  percentage: Text("40%", style: bodySmall),
                  percentageValue: 0.40,
                  gapSize: 50,
                  color: Colors.blue)
            ],
          ),
        ),
        IncomeExpenseListView(
          modelType: InvestmentModel.type,
          investmentModels: buildInvestmentModel(),
          itemColor: Theme.of(context).cardColor,
          elevation: 10,
          margin: 10,
        ),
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
