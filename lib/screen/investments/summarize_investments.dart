import 'package:fire_wealth_flow/screen/investments/screen_data_model/investment.dart';

class SummariseInvestments {

  double stockPercentage = 0;
  double cryptoPercentage = 0;
  double realEstatePercentage = 0;
  double othersPercentage = 0;

  void summarize(List<Investment> investments) {

    double totalInvested = investments
        .map((investment) => investment.amount)
        .fold(0, (value, element) => value + element);

    if (totalInvested == 0) {
      stockPercentage = 0;
      cryptoPercentage = 0;
      realEstatePercentage = 0;
      othersPercentage = 0;
      return;
    }

    stockPercentage = _calculatePercentage(investments, totalInvested, InvestmentType.STOCK);
    cryptoPercentage = _calculatePercentage(investments, totalInvested, InvestmentType.CRYPTO);
    realEstatePercentage = _calculatePercentage(investments, totalInvested, InvestmentType.REAL_ESTATE);
    othersPercentage = _calculatePercentage(investments, totalInvested, InvestmentType.OTHERS);

  }

  double _calculatePercentage(List<Investment> investments, double totalInvested, InvestmentType type) {
    List<Investment> filteredInvestments = investments
        .where((value) => type.name == value.type.name)
        .toList();
    double investmentTypeTotal = filteredInvestments.map((investment) => investment.amount).fold(0, (value, element) => element + value);
    return investmentTypeTotal / totalInvested * 100;
  }

}