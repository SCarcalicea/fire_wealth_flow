import 'package:intl/intl.dart';

NumberFormat getCompactFormatter() {
  return NumberFormat.compact();
}

double calculatePercentage(double x, double y) {
  if (y == 0) {
    return 100;
  }

  double percentage = (x / y) * 100;
  return double.parse(percentage.toStringAsFixed(2));
}

double twoDigitsDouble(double value) {
  return double.parse(value.toStringAsFixed(2));
}