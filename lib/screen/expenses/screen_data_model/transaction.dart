class FinancialTransaction {
  final IncomeType incomeType;
  final ExpenseType expenseType;
  final String uuid;
  final String title;
  final dynamic amount;
  final DateTime date;
  final TransactionType type;
  final String userId;

  FinancialTransaction(this.incomeType, this.expenseType,
      {required this.uuid,
      required this.title,
      required this.amount,
      required this.date,
      required this.type,
      required this.userId});

  factory FinancialTransaction.fromMap(Map<String, dynamic> data) {
    return FinancialTransaction(IncomeType.values[data['incomeType']],
        ExpenseType.values[data['expenseType']],
        uuid: data['uuid'],
        title: data['title'],
        amount: data['amount'],
        date: data['date'].toDate(),
        type: TransactionType.values[data['type']],
        userId: data['userId']);
  }

  Map<String, dynamic> toMap() {
    return {
      'incomeType': incomeType.index,
      'expenseType': expenseType.index,
      'uuid': uuid,
      'title': title,
      'amount': amount,
      'date': date,
      'type': type.index,
      'userId': userId
    };
  }
}

enum TransactionType {
  income,
  expense,
}

enum ExpenseType {
  needs,
  wants,
  savings
}

enum IncomeType {
  active,
  passive
}
