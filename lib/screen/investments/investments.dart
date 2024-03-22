import 'package:fire_core_components/fire_core_components.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class Investments extends StatefulWidget {
  const Investments({super.key});

  @override
  State<Investments> createState() => _Investments();
}

class _Investments extends State<Investments> {

  @override
  Widget build(BuildContext context) {

    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? bodySmall = Theme.of(context).textTheme.bodyMedium;
    TextStyle? titleSmall = Theme.of(context).textTheme.titleSmall;

    return ScrollableScaffold(
      title: Text(
          "INVESTMENTS",
          style: appBarTitleStyle),
      headerWidget: Container(
        color: Theme.of(context).primaryColor,
        child:
        RoundedRectangularButton(
          label: const Text("Add Investment"),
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
                  firstText: "Total Invested",
                  firstValue: "3.5k \$",
                  secondText: "Current value",
                  secondValue: "5.2k \$"),
              IncomeExpenseChart(
                margins: 20,
                pieChartSectionData: [
                  PieChartSectionData(
                      color: Colors.purple,
                      value: 60.0,
                      title: "Stock",
                      titleStyle: titleSmall,
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.blue,
                      value: 40.0,
                      title: "Crypto",
                      titleStyle: titleSmall,
                      radius: 20.00)
                ],
                pieChartSectionDetails: const [
                  ChartDetail(color: Colors.purple, text: "Stock", isSquare: false),
                  ChartDetail(color: Colors.blue, text: "Crypto", isSquare: false),
                  ChartDetail(color: Colors.orange, text: "Real estate", isSquare: false),
                  ChartDetail(color: Colors.grey, text: "Other", isSquare: false),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: Column(
                  children: [
                    SubcategoryProgressIndicator(
                        description: Text("Stock", style: bodySmall),
                        percentage: Text("60%", style: bodySmall),
                        percentageValue: 0.60,
                        gapSize: 100,
                        color: Colors.purple),
                    SubcategoryProgressIndicator(
                        description: Text("Crypto", style: bodySmall),
                        percentage: Text("40%", style: bodySmall),
                        percentageValue: 0.40,
                        gapSize: 50,
                        color: Colors.blue),
                    SubcategoryProgressIndicator(
                        description: Text("Real estate", style: bodySmall),
                        percentage: Text("0%", style: bodySmall),
                        percentageValue: 0,
                        gapSize: 50,
                        color: Colors.orange),
                    SubcategoryProgressIndicator(
                        description: Text("Other", style: bodySmall),
                        percentage: Text("0%", style: bodySmall),
                        percentageValue: 0,
                        gapSize: 50,
                        color: Colors.grey)
                  ],
                ),
              ),
              IncomeExpenseListView(
                modelType: InvestmentModel.type,
                investmentModels: buildInvestmentModel(context),
                itemColor: Theme.of(context).cardColor,
                elevation: 10,
                margin: 10,
              )
            ]
            )
        )
      ],
    );
  }

  List<InvestmentModel> buildInvestmentModel(BuildContext context) {
    List<InvestmentModel> investmentModel = [];

    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? labelMedium = Theme.of(context).textTheme.labelMedium;

    for (int i = 0; i < 5; i++) {
      investmentModel.add(InvestmentModel(
          itemTitle: "Binance",
          itemDetailsLine1: "Initial value: 1.24k \$",
          itemDetailsLine2: "Current value: 1.24k \$",
      titleStyle: headlineSmall,
      detailsStyle: labelMedium));
    }

    return investmentModel;
  }

}
