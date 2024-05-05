
import 'package:fire_wealth_flow/screen/expenses/screen_data_model/transaction.dart';

class IncomeAndExpensesData {
  double needsPercentage = 0;
  double wantsPercentage = 0;
  double savingsPercentage = 0;

  double incomePercentage = 0;
  double incomeVsSavingsPercentage = 0;

  bool showExpensesChart = false;
  bool showIncomeChart = false;

  void summarize(List<FinancialTransaction> monthlyTransactions) {
    double totalMonthExpenses = monthlyTransactions
        .where((element) => element.type == TransactionType.expense)
        .map((e) => e.amount)
        .fold(0, (value, element) => value + element);

    List<FinancialTransaction> expenses = monthlyTransactions
        .where((element) => element.type == TransactionType.expense)
        .toList();

    double totalIncome = monthlyTransactions
        .where((element) => element.type == TransactionType.income)
        .map((e) => e.amount)
        .fold(0, (previousValue, element) => element + previousValue);

    if(monthlyTransactions.isEmpty) {
      needsPercentage = 0.0;
      wantsPercentage = 0.0;
      savingsPercentage = 0.0;
      incomePercentage = 0.0;
      incomeVsSavingsPercentage = 0.0;
      showExpensesChart = false;
      showIncomeChart = false;
    }

    if (totalMonthExpenses != 0) {
      needsPercentage =
          _calculatePercentage(expenses, totalMonthExpenses, ExpenseType.needs);
      wantsPercentage =
          _calculatePercentage(expenses, totalMonthExpenses, ExpenseType.wants);
      savingsPercentage =
          _calculatePercentage(expenses, totalMonthExpenses, ExpenseType.savings);
      showExpensesChart = true;
    } else {
      showExpensesChart = false;
    }

    if (totalIncome != 0) {
      incomeVsSavingsPercentage = _calculatePercentage(
          expenses, totalIncome, ExpenseType.savings);
      incomePercentage = 100 - incomeVsSavingsPercentage;
      showIncomeChart = true;
    } else {
      showIncomeChart = false;
    }

  }

  double _calculatePercentage(List<FinancialTransaction> monthlyTransactions,
      double monthTotal, ExpenseType type) {
    List<FinancialTransaction> filteredExpenses = monthlyTransactions
        .where((value) => type.name == value.expenseType.name)
        .toList();
    double expenseTypeTotal = filteredExpenses
        .map((e) => e.amount)
        .fold(0, (value, element) => element + value);
    return expenseTypeTotal / monthTotal * 100;
  }
}
