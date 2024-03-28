import 'package:fire_wealth_flow/commons/functions/net_worth_data.dart';

import '../../screen/main_screen/screen_data_model/user_settings.dart';

class FireProgressCalculator {

  double initialMonthlyExpenses = 0.0;
  double debtPayments = 0.0;
  double actualMonthlyExpenses = 0.0;

  double monthlyExpenses = 0.0;
  double estimatedInvestmentsForFIRE = 0.0;
  double yearlyIncomeFromFIRE = 0.0;
  double monthlyIncomeFromFire = 0.0;

  double passiveIncome = 0.0;
  double passiveIncomeFromDebt = 0.0;
  double progressPercentage = 0.0;

  double totalPassiveIncome = 0.0;

  FireProgressCalculator(UserSettings? userSettings, NetWorthData netWorthData) {
    _calculateFireProgress(userSettings, netWorthData);
  }

  double _calculateFireProgress(UserSettings? userSettings, NetWorthData netWorthData) {
    if (_toDouble(userSettings!.monthlyExpenses) == 0) {
      return 0.0;
    }
    initialMonthlyExpenses = _toDouble(userSettings.monthlyExpenses);
    debtPayments =
    userSettings.debts.fold(0.0, (value, element) => value + element.payment);
    actualMonthlyExpenses = initialMonthlyExpenses + debtPayments;

    monthlyExpenses = actualMonthlyExpenses * 12;
    estimatedInvestmentsForFIRE = monthlyExpenses * 25;
    yearlyIncomeFromFIRE = (estimatedInvestmentsForFIRE / 100) * 4;
    monthlyIncomeFromFire = yearlyIncomeFromFIRE / 12;

    if (yearlyIncomeFromFIRE == 0) {
      return 0.0;
    }

    passiveIncome = _toDouble(userSettings.passiveIncome);
    totalPassiveIncome = netWorthData.allAssets.map((asset) => asset.monthlyIncome)
        .fold(0.0, (previousValue, element) => element + previousValue);
    if (totalPassiveIncome == 0.0) {
      totalPassiveIncome = passiveIncome;
    }

    progressPercentage =
        totalPassiveIncome / monthlyIncomeFromFire;

    if (progressPercentage > 1) return 1;
    if (progressPercentage < 0) return 0;

    return progressPercentage;
  }

  double _toDouble(String value) {
    return double.parse(value);
  }

}