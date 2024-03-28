import '../../../commons/utils/dynamic_to_double.dart';

class Debt {
  String title;
  double debt;
  int period;
  double yield;
  double income;
  double payment;
  double debtReselValue;
  DateTime? createdAt;

  Debt(
      {required this.title,
      required this.debt,
      required this.period,
      required this.yield,
      required this.income,
      required this.payment,
      required this.debtReselValue,
      required this.createdAt});

  factory Debt.fromMap(Map<String, dynamic> data) {
    return Debt(
        title: data['title'],
        debt: convertToDouble(data['debt']),
        period: data['period'],
        yield: convertToDouble(data['yield']),
        income: convertToDouble(data['income']),
        payment: convertToDouble(data['payment']),
        debtReselValue: convertToDouble(data['debtReselValue']),
        createdAt: data['createdAt'] == null ? DateTime.now() : data['createdAt'].toDate());
  }

  factory Debt.empty() {
    return Debt(title: '', debt: 0, debtReselValue: 0, income: 0, payment: 0, period: 0, yield: 0, createdAt: DateTime.now());
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'debt': debt,
      'period': period,
      'yield': yield,
      'income': income,
      'payment': payment,
      'debtReselValue': debtReselValue,
      'createdAt': createdAt
    };
  }
}
