import 'package:fire_wealth_flow/screen/debts/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';
import 'package:fire_wealth_flow/screen/net_worth/screen_state/asset_state.dart';

import '../../screen/debts/i18n/debts_key_words.dart';
import '../../screen/expenses/screen_data_model/transaction.dart';
import '../../screen/main_screen/screen_data_model/user_settings.dart';
import '../../screen/net_worth/screen_data_model/asset.dart';
import '../utils/debt_to_asset.dart';
import '../utils/math_utils.dart';

class NetWorthData {

  double totalGrossValue = 0.0;
  double totalNetValue = 0.0;
  List<Asset> allAssets = [];

  double savings = 0.0;
  double income = 0.0;

  double incomePercentage = 0.0;
  double savingsPercentage = 0.0;

  String currency = '';

  NetWorthData(IncomeExpensesState incomeExpensesState, UserSettings userInitialSettings, AssetState assetState, DebtManagementLocalizations localizations) {
    _calculate(incomeExpensesState, userInitialSettings, assetState, localizations);
  }

  void _calculate(IncomeExpensesState incomeExpensesState, UserSettings userInitialSettings, AssetState assetState, DebtManagementLocalizations localizations) {
    List<Asset> assets = assetState.asset
        .where((element) => element.createdBy == userInitialSettings.userId)
        .toList();

    allAssets = userInitialSettings.debts
        .where((debt) => debt.debtReselValue > debt.debt)
        .map((debt) => toAsset(debt, userInitialSettings))
        .toList()
      ..addAll(assets);

    totalGrossValue = userInitialSettings.debts
        .map((debt) => debt.debtReselValue)
        .fold(0, (previousValue, element) => element + previousValue);

    double totalDebtValue = userInitialSettings.debts
        .map((debt) => debt.debt)
        .fold(0, (previousValue, element) => element + previousValue);

    double totalAssetValue = assets
        .map((asset) => asset.value)
        .fold(0, (previousValue, element) => element + previousValue);

    totalGrossValue += totalAssetValue;

    savings = incomeExpensesState.transactions
        .where((element) => element.type == TransactionType.expense)
        .where((element) => element.expenseType == ExpenseType.savings)
        .map((e) => e.amount)
        .fold(0.0, (previousValue, element) => previousValue + element);

    income = incomeExpensesState.transactions
        .where((element) => element.type == TransactionType.income)
        .where((element) => element.incomeType == IncomeType.active || element.incomeType == IncomeType.passive)
        .map((e) => e.amount)
        .fold(0.0, (previousValue, element) => previousValue + element);

    if (savings == 0.0 && income == 0.0) {
      incomePercentage = 0.0;
      savingsPercentage = 0.0;
    } else {
      savingsPercentage = calculatePercentage(savings, income);
      incomePercentage = 100 - savingsPercentage;
    }

    totalNetValue = totalGrossValue - totalDebtValue;

    currency = localizations.translate(DebtKeyWords.currency);
  }
}
