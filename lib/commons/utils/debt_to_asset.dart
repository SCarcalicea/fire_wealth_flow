import '../../screen/debts/screen_data_model/debt.dart';
import '../../screen/main_screen/screen_data_model/user_settings.dart';
import '../../screen/net_worth/screen_data_model/asset.dart';

Asset toAsset(Debt debt, UserSettings userSettings) {
  return Asset(
      uuid: userSettings.userId,
      createdBy: userSettings.userId,
      title: debt.title,
      value: debt.debt,
      monthlyIncome: debt.income,
      createdAt: DateTime.now());
}
