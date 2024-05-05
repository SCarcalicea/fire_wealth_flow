import 'package:fire_wealth_flow/screen/investments/i18n/investments_key_words.dart';
import 'package:fire_wealth_flow/screen/investments/screen_data_model/investment.dart';

String mapInvestmentTypeToKeyword(InvestmentType investmentType) {

  switch(investmentType) {
    case InvestmentType.crypto:
      return InvestmentsKeyWords.crypto;
    case InvestmentType.stock:
      return InvestmentsKeyWords.stock;
    case InvestmentType.realEstate:
      return InvestmentsKeyWords.realEstate;
    case InvestmentType.others:
      return InvestmentsKeyWords.other;
  }

}