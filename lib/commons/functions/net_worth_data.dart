import 'package:fire_wealth_flow/screen/net_worth/screen_state/asset_state.dart';

import '../../screen/main_screen/screen_data_model/user_settings.dart';
import '../../screen/net_worth/screen_data_model/asset.dart';
import '../utils/debt_to_asset.dart';

class NetWorthData {

  double totalGrossValue = 0.0;
  double totalNetValue = 0.0;
  List<Asset> allAssets = [];

  NetWorthData(UserSettings userInitialSettings, AssetState assetState) {
    _calculate(userInitialSettings, assetState);
  }

  void _calculate(UserSettings userInitialSettings, AssetState assetState) {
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

    double totalMonthlyIncome = userInitialSettings.debts
        .map((debt) => debt.income)
        .fold(0, (previousValue, element) => element + previousValue);
    double totalMonthlyExpenses = userInitialSettings.debts
        .map((debt) => debt.payment)
        .fold(0, (previousValue, element) => element + previousValue);

    double totalIncomeFromAssets = assets
        .map((asset) => asset.monthlyIncome)
        .fold(0, (previousValue, element) => element + previousValue);
    double totalAssetValue = assets
        .map((asset) => asset.value)
        .fold(0, (previousValue, element) => element + previousValue);
    totalGrossValue += totalAssetValue;

    double totalIncome = totalMonthlyIncome +
        double.parse(userInitialSettings.activeIncome) +
        double.parse(userInitialSettings.passiveIncome) +
        totalIncomeFromAssets;
    double totalExpenses = totalMonthlyExpenses +
        double.parse(userInitialSettings.monthlyExpenses);

    totalNetValue = totalGrossValue - totalDebtValue;
  }
}
