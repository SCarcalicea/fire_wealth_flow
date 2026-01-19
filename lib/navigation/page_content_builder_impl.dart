import 'package:fire_core_components/fire_core_components.dart';
import 'package:fire_wealth_flow/screen/dashboard/dashboard.dart';
import 'package:fire_wealth_flow/screen/debts/screen/debts.dart';
import 'package:fire_wealth_flow/screen/expenses/screen/expenses.dart';
import 'package:fire_wealth_flow/screen/investments/screen/investments.dart';
import 'package:fire_wealth_flow/screen/net_worth/screen/net_worth.dart';
import 'package:fire_wealth_flow/screen/import/import_screen.dart';

class PageContentBuilderImpl extends PageContentBuilderInterface {
  PageContentBuilderImpl() {
    selectedIndex = 2;
    selectedWidget = const Dashboard();
  }

  @override
  void handleScreenChanged(int selectedScreen) {
    switch (selectedScreen) {
      case 0:
        selectedWidget = const Investments();
      case 1:
        selectedWidget = const Expenses();
      case 2:
        selectedWidget = const Dashboard();
      case 3:
        selectedWidget = const NetWorth();
      case 4:
        selectedWidget = const Debts();
      case 5:
        selectedWidget = const ImportScreen();
      default:
        selectedWidget = const Dashboard();
    }

    selectedIndex = selectedScreen;
    notifyListeners();
  }
}
