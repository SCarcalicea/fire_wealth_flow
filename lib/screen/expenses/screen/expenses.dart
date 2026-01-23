import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/screen/import/import_screen.dart';
import 'package:fire_wealth_flow/commons/dialogs/month_selector/month_selector_dialog.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../commons/constants/dialog_constants.dart';
import '../../../commons/dialogs/about/about_expenses.dart';
import '../../../commons/dialogs/add_transaction_dialog.dart';
import '../../../commons/dialogs/edit_transaction_dialog.dart';
import '../../../commons/functions/expenses_data.dart';
import '../../../commons/utils/math_utils.dart';
import '../../../commons/widgets/coming_soon.dart';
import '../../expenses/i18n/expenses_key_words.dart';
import '../i18n/localizations.dart';
import '../screen_data_model/transaction.dart';
import '../screen_state/expense_state.dart';

class Expenses extends StatefulWidget {
  const Expenses({super.key});

  @override
  State<Expenses> createState() => _Expenses();
}

class _Expenses extends State<Expenses> {
  List<FinancialTransaction> transactions = [];
  double totalIncome = 0;
  double totalExpense = 0;

  int touchedIndex = -1;
  IncomeAndExpensesData summariseTransactions = IncomeAndExpensesData();

  @override
  Widget build(BuildContext context) {
    TextStyle? appBarTitleStyle = Theme.of(context).textTheme.displaySmall;
    TextStyle? headlineSmall = Theme.of(context).textTheme.headlineSmall;
    TextStyle? bodySmall = Theme.of(context).textTheme.bodyMedium;
    TextStyle? titleSmall = Theme.of(context).textTheme.titleSmall;
    // Format the dates to extract only the date part
    DateFormat dateOnly = DateFormat('yyyy-MM-dd');

    return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
      return Consumer<IncomeExpensesState>(
          builder: (context, incomeExpensesState, _) {
        String userId = fireAuthState.userId!;
        transactions =
            incomeExpensesState.withUser(userId).transactions.toList();

        summariseTransactions.summarize(transactions);
        final localizations = IncomeExpensesLocalizations.of(context)!;
        final NumberFormat numberFormatter = NumberFormat.decimalPattern();
        final double incomeTotal = transactions
            .where((element) => element.type == TransactionType.income)
            .map((element) => element.amount)
            .fold(0.0, (previousValue, element) => previousValue + element);
        final double expenseTotal = transactions
            .where((element) => element.type == TransactionType.expense)
            .map((element) => element.amount)
            .fold(0.0, (previousValue, element) => previousValue + element);
        final double leftoverTotal = incomeTotal - expenseTotal;

        return ScrollableScaffold(
          title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                  localizations
                      .translate(ExpensesKeyWords.incomeExpenseScreenTitle),
                  style: appBarTitleStyle)),
          leading: PopupMenuButton(
              icon: const Icon(Icons.info_outline),
              onSelected: (String choice) {
                handleAboutChoice(context, choice);
              },
              itemBuilder: (BuildContext context) {
                return {DialogConstants.aboutExpenses}.map((String choice) {
                  return PopupMenuItem<String>(
                      value: choice,
                      child: Text(localizations.translate(choice)));
                }).toList();
              }),
          headerWidget: Container(
            color: Theme.of(context).primaryColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                RoundedRectangularButton(
                  label: Text(
                      localizations.translate(ExpensesKeyWords.addTransaction)),
                  action: () {
                    // Show dialog to add a new transaction
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AddTransactionDialog(
                          onTransactionAdded:
                              (FinancialTransaction newTransaction) {
                            setState(() {
                              transactions.add(newTransaction);
                              if (newTransaction.type ==
                                  TransactionType.income) {
                                totalIncome += newTransaction.amount;
                              } else {
                                totalExpense += newTransaction.amount;
                              }
                              incomeExpensesState.create(newTransaction);
                            });
                          },
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.add),
                ),
                RoundedRectangularButton(
                  label: Text(localizations
                      .translate(ExpensesKeyWords.importTransactions)),
                  action: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ImportScreen()),
                    );
                  },
                  icon: const Icon(Icons.hub),
                ),
              ],
            ),
          ),
          expandedBody: ComingSoon(textStyle: headlineSmall),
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
                    firstText:
                        localizations.translate(ExpensesKeyWords.totalIncome),
                    firstValue:
                        '${numberFormatter.format(incomeTotal)}'
                        ' ${localizations.translate(ExpensesKeyWords.currency)}',
                    secondText:
                        localizations.translate(ExpensesKeyWords.totalExpense),
                    secondValue:
                        '${numberFormatter.format(expenseTotal)}'
                        ' ${localizations.translate(ExpensesKeyWords.currency)}'),
              ),
              Card(
                elevation: 10,
                margin:
                    const EdgeInsets.only(left: 20, right: 20, bottom: 10),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            localizations.translate(ExpensesKeyWords.leftover),
                            style: bodySmall),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                              '${numberFormatter.format(leftoverTotal)} ${localizations.translate(ExpensesKeyWords.currency)}',
                              style: headlineSmall),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IncomeExpenseChart(
                pieChartSectionData: [
                  PieChartSectionData(
                      color: Colors.green,
                      value: twoDigitsDouble(
                          summariseTransactions.needsPercentage),
                      title: localizations
                          .translate(ExpensesKeyWords.needsCategory),
                      titleStyle: titleSmall,
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.blue,
                      value: twoDigitsDouble(
                          summariseTransactions.wantsPercentage),
                      titleStyle: titleSmall,
                      title: localizations
                          .translate(ExpensesKeyWords.wantsCategory),
                      radius: 20.00),
                  PieChartSectionData(
                      color: Colors.red,
                      value: twoDigitsDouble(
                          summariseTransactions.savingsPercentage),
                      titleStyle: titleSmall,
                      title: localizations
                          .translate(ExpensesKeyWords.savingsCategory),
                      radius: 20.00)
                ],
                pieChartSectionDetails: [
                  ChartDetail(
                      color: Colors.green,
                      text: localizations
                          .translate(ExpensesKeyWords.needsCategory),
                      isSquare: false),
                  ChartDetail(
                      color: Colors.blue,
                      text: localizations
                          .translate(ExpensesKeyWords.wantsCategory),
                      isSquare: false),
                  ChartDetail(
                      color: Colors.red,
                      text: localizations
                          .translate(ExpensesKeyWords.savingsCategory),
                      isSquare: false)
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: Column(
                  children: [
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations
                                .translate(ExpensesKeyWords.needsCategory),
                            style: bodySmall),
                        percentage: Text(
                            '${twoDigitsDouble(summariseTransactions.needsPercentage)} %',
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseTransactions.needsPercentage / 100),
                        gapSize: 50,
                        color: Colors.green),
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations
                                .translate(ExpensesKeyWords.wantsCategory),
                            style: bodySmall),
                        percentage: Text(
                            '${twoDigitsDouble(summariseTransactions.wantsPercentage)} %',
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseTransactions.wantsPercentage / 100),
                        gapSize: 50,
                        color: Colors.blue),
                    SubcategoryProgressIndicator(
                        description: Text(
                            localizations
                                .translate(ExpensesKeyWords.savingsCategory),
                            style: bodySmall),
                        percentage: Text(
                            '${twoDigitsDouble(summariseTransactions.savingsPercentage)} %',
                            style: bodySmall),
                        percentageValue: twoDigitsDouble(
                            summariseTransactions.savingsPercentage / 100),
                        gapSize: 50,
                        color: Colors.red),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                child: Text(
                    localizations.translate(ExpensesKeyWords.intervalHint),
                    style: bodySmall?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
              ),
              Card(
                child: TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return MonthSelectorDialog(
                              incomeExpensesState: incomeExpensesState);
                        },
                      ).then((value) => setState(() {
                            summariseTransactions.summarize(transactions);
                          }));
                    },
                    child: Text(
                        "${dateOnly.format(incomeExpensesState.startOfMonth.toLocal())} - ${dateOnly.format(incomeExpensesState.endOfMonth.toLocal())}")),
              ),
              buildExpenseListView(
                  context,
                  buildExpenseModel(context, incomeExpensesState, transactions,
                      localizations))
            ]))
          ],
        );
      });
    });
  }

  Widget buildExpenseListView(
      BuildContext context, List<ExpenseModel> expenseModels) {
    return ListView.builder(
        padding: const EdgeInsets.only(top: 0, left: 10, right: 10),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: expenseModels.length,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          ExpenseModel model = expenseModels[index];
          return Card(
              surfaceTintColor: Theme.of(context).cardColor,
              elevation: 10,
              child: ListTile(
                leading: Icon(
                  model.isExpense ? Icons.paid_outlined : Icons.money_off,
                  color: model.isExpense ? Colors.green : Colors.red,
                ),
                onTap: model.action,
                title: Text(model.itemDetails, style: model.titleStyle),
                subtitle: Text(model.itemDate, style: model.detailsStyle),
                trailing: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.35),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(model.itemValue,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: model.isExpense
                                ? Colors.green
                                : Colors.red)),
                  ),
                ),
              ));
        });
  }

  void handleAboutChoice(BuildContext context, String choice) {
    switch (choice) {
      case DialogConstants.aboutExpenses:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return const AboutExpenses();
          },
        );
        break;
      default:
    }
  }

  Future<void> updateTransaction(FinancialTransaction transaction,
      IncomeExpensesState incomeExpensesState) async {
    try {
      await incomeExpensesState.update(transaction);
      setState(() {
        calculateTotals();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Failed to update transaction: $e');
      }
    }
  }

  Future<void> deleteTransaction(FinancialTransaction transaction,
      IncomeExpensesState incomeExpensesState) async {
    try {
      incomeExpensesState.delete(transaction);
      setState(() {
        transactions.remove(transaction);
        calculateTotals();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Failed to delete transaction: $e');
      }
    }
  }

  void calculateTotals() {
    totalIncome = 0;
    totalExpense = 0;

    for (FinancialTransaction transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
      }
    }
  }

  List<ExpenseModel> buildExpenseModel(
      BuildContext context,
      IncomeExpensesState incomeExpensesState,
      List<FinancialTransaction> transactions,
      IncomeExpensesLocalizations localizations) {
    List<ExpenseModel> expenseModel = [];
    final NumberFormat numberFormatter = NumberFormat.decimalPattern();

    for (FinancialTransaction transaction in transactions) {
      expenseModel.add(ExpenseModel(
          action: () {
            // Open edit transaction dialog
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return EditTransactionDialog(
                  transaction: transaction,
                  onTransactionUpdated:
                      (FinancialTransaction updatedTransaction) {
                    updateTransaction(updatedTransaction, incomeExpensesState);
                  },
                  onTransactionDeleted: () {
                    deleteTransaction(transaction, incomeExpensesState);
                  },
                );
              },
            );
          },
          titleStyle: Theme.of(context).textTheme.titleMedium,
          detailsStyle: Theme.of(context).textTheme.bodySmall,
          isExpense: transaction.type == TransactionType.income,
          itemDetails: transaction.title,
          itemDate: DateFormat.yMMMEd().format(transaction.date.toLocal()),
          itemValue:
              '${numberFormatter.format(transaction.amount)} ${localizations.translate(ExpensesKeyWords.currency)}'));
    }

    return expenseModel;
  }

  void handleChoice(BuildContext context, String choice,
      IncomeExpensesState incomeExpensesState) {
    switch (choice) {
      case DialogConstants.selectMonth:
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return MonthSelectorDialog(
                incomeExpensesState: incomeExpensesState);
          },
        );
        break;
      default:
    }
  }
}
