
import '../../../commons/utils/dynamic_to_double.dart';

class Asset {
  final String uuid;
  final String createdBy;
  final String title;
  final double value;
  final double monthlyIncome;

  Asset(
      {required this.uuid,
      required this.createdBy,
      required this.title,
      required this.value,
      required this.monthlyIncome});

  factory Asset.fromMap(Map<String, dynamic> data) {
    return Asset(
        uuid: data['uuid'],
        createdBy: data['createdBy'],
        title: data['title'],
        value: convertToDouble(data['value']),
        monthlyIncome: convertToDouble(data['monthlyIncome']));
  }

  factory Asset.empty() {
    return Asset(
        uuid: '', createdBy: '', title: '', value: 0, monthlyIncome: 0);
  }

  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'createdBy': createdBy,
      'title': title,
      'value': value,
      'monthlyIncome': monthlyIncome
    };
  }

  @override
  bool operator ==(other) {
    return (other is Asset &&
        other.uuid == uuid &&
        other.createdBy == createdBy &&
        other.title == title);
  }

  @override
  int get hashCode => uuid.hashCode + createdBy.hashCode + title.hashCode;



}