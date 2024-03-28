import '../../../commons/utils/dynamic_to_double.dart';

class Investment {
  final String uuid;
  final String createdBy;
  final InvestmentType type;
  final double amount;
  final double reselValue;
  final String instrumentName;
  final DateTime? createdAt;

  Investment(
      {required this.uuid,
      required this.createdBy,
      required this.type,
      required this.amount,
      required this.reselValue,
      required this.instrumentName,
      required this.createdAt});

  factory Investment.fromMap(Map<String, dynamic> data) {
    return Investment(
        uuid: data['uuid'],
        createdBy: data['createdBy'],
        type: InvestmentType.values[data['type']],
        amount: convertToDouble(data['amount']),
        reselValue: convertToDouble(data['reselValue']),
        instrumentName: data['instrumentName'],
        createdAt: data['createdAt'] == null ? DateTime.now() : data['createdAt'].toDate());
  }

  factory Investment.empty() {
    return Investment(uuid: '', createdBy: '', type: InvestmentType.CRYPTO, amount: 0, reselValue: 0, instrumentName: '', createdAt: DateTime.now());
  }

  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'createdBy': createdBy,
      'type': type.index,
      'amount': amount,
      'reselValue': reselValue,
      'instrumentName': instrumentName,
      'createdAt': createdAt
    };
  }
}

enum InvestmentType {
  STOCK,
  CRYPTO,
  REAL_ESTATE,
  OTHERS;
}
