import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';

import '../../screen/debts/i18n/debts_key_words.dart';
import '../../screen/debts/i18n/localizations.dart';
import '../../screen/expenses/screen_data_model/transaction.dart';
import '../../screen/main_screen/screen_data_model/user_settings.dart';
import '../utils/math_utils.dart';

class DebtsData {

  double debtPercentageOfIncome = 0.0;
  double incomePercentage = 0.0;
  String currency = '';

  DebtsData(IncomeExpensesState incomeExpensesState, UserSettings userInitialSettings, DebtManagementLocalizations localizations) {
    _calculateDebtsData(incomeExpensesState, userInitialSettings, localizations);
  }

  void _calculateDebtsData(IncomeExpensesState incomeExpensesState, UserSettings userInitialSettings, DebtManagementLocalizations localizations) {

    double income = incomeExpensesState.transactions
        .where((element) => element.type == TransactionType.income)
        .where((element) => element.incomeType == IncomeType.active || element.incomeType == IncomeType.passive)
        .map((e) => e.amount)
        .fold(0.0, (previousValue, element) => previousValue + element);

    double debt = userInitialSettings.debts.map((element) => element.payment).fold(0.0, (previousValue, element) => previousValue + element);

    if (debt == 0.0 && income == 0.0) {
      debtPercentageOfIncome = 0.0;
      incomePercentage = 0.0;
    } else {
      debtPercentageOfIncome = calculatePercentage(debt, income);
      incomePercentage = 100 - debtPercentageOfIncome;
    }

    currency = localizations.translate(DebtKeyWords.currency);
  }
}
