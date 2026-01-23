import '../../debts/screen_data_model/debt.dart';

class UserSettings {
  String userId;
  final dynamic activeIncome;
  final dynamic passiveIncome;
  final dynamic monthlyExpenses;
  final List<Debt> debts;
  int uploadCount;
  DateTime? lastUploadDate;

  UserSettings(
      {required this.userId,
      required this.activeIncome,
      required this.passiveIncome,
      required this.monthlyExpenses,
      required this.debts,
      this.uploadCount = 0,
      this.lastUploadDate});

  factory UserSettings.fromMap(Map<String, dynamic> data) {
    return UserSettings(
        userId: data['userId'],
        activeIncome: data['activeIncome'],
        passiveIncome: data['passiveIncome'],
        monthlyExpenses: data['monthlyExpenses'],
        debts: data['debts']
            .map<Debt>((mapString) => Debt.fromMap(mapString))
            .toList(),
        uploadCount: data['uploadCount'] ?? 0,
        lastUploadDate: data['lastUploadDate'] != null
            ? DateTime.parse(data['lastUploadDate'])
            : null);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'activeIncome': activeIncome,
      'passiveIncome': passiveIncome,
      'monthlyExpenses': monthlyExpenses,
      'debts': debts.map((debt) => debt.toMap()).toList(),
      'uploadCount': uploadCount,
      'lastUploadDate': lastUploadDate?.toIso8601String()
    };
  }
}
