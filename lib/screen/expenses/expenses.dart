import 'package:fire_core_components/fire_core_components.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class Expenses extends StatefulWidget {
  const Expenses({super.key});

  @override
  State<Expenses> createState() => _Expenses();
}

class _Expenses extends State<Expenses> {
  @override
  Widget build(BuildContext context) {
    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? bodySmall = Theme.of(context).textTheme.bodyMedium;
    TextStyle? titleSmall = Theme.of(context).textTheme.titleSmall;

    return ScrollableScaffold(
      title: Text("EXPENSES", style: appBarTitleStyle),
      headerWidget: Container(
        color: Theme.of(context).primaryColor,
        child: RoundedRectangularButton(
          label: const Text("Add Expense"),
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
              firstText: "Total Income",
              firstValue: "3.5k \$",
              secondText: "Total Expense",
              secondValue: "5.2k \$"),
          IncomeExpenseChart(
            pieChartSectionData: [
              PieChartSectionData(
                  color: Colors.green,
                  value: 35.0,
                  title: "Needs",
                  titleStyle: titleSmall,
                  radius: 20.00),
              PieChartSectionData(
                  color: Colors.blue,
                  value: 30.0,
                  titleStyle: titleSmall,
                  title: "Wants",
                  radius: 20.00),
              PieChartSectionData(
                  color: Colors.red,
                  value: 45.0,
                  titleStyle: titleSmall,
                  title: "Savings",
                  radius: 20.00)
            ],
            pieChartSectionDetails: const [
              ChartDetail(color: Colors.green, text: "Needs", isSquare: false),
              ChartDetail(color: Colors.blue, text: "Wants", isSquare: false),
              ChartDetail(color: Colors.red, text: "Savings", isSquare: false)
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20, left: 20),
            child: Column(
              children: [
                SubcategoryProgressIndicator(
                    description: Text("Needs", style: bodySmall),
                    percentage: Text("13%", style: bodySmall),
                    percentageValue: 0.13,
                    gapSize: 50,
                    color: Colors.green),
                SubcategoryProgressIndicator(
                    description: Text("Wants", style: bodySmall),
                    percentage: Text("67%", style: bodySmall),
                    percentageValue: 0.67,
                    gapSize: 50,
                    color: Colors.blue),
                SubcategoryProgressIndicator(
                    description: Text("Savings", style: bodySmall),
                    percentage: Text("20%", style: bodySmall),
                    percentageValue: 0.20,
                    gapSize: 50,
                    color: Colors.red),
              ],
            ),
          ),
          IncomeExpenseListView(
              modelType: ExpenseModel.type,
              expenseModels: buildExpenseModel(context),
              itemColor: Theme.of(context).cardColor,
              elevation: 10,
              margin: 10)
        ]))
      ],
    );
  }

  List<ExpenseModel> buildExpenseModel(BuildContext context) {
    List<ExpenseModel> expenseModel = [];

    for (int i = 0; i < 5; i++) {
      expenseModel.add(ExpenseModel(
          action: () {},
          titleStyle: Theme.of(context).textTheme.titleMedium,
          detailsStyle: Theme.of(context).textTheme.bodySmall,
          isExpense: i % 2 == 0,
          itemDetails: i % 2 == 0 ? "Income" : "Expense",
          itemDate: DateUtils.dateOnly(DateTime.now()).toString(),
          itemValue: "-1.05k \$"));
    }

    return expenseModel;
  }
}
