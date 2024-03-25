
double convertToDouble(dynamic amountData) {
  if (amountData is double) {
    return amountData;
  } else if (amountData is int) {
    return amountData.toDouble();
  } else {
    return double.parse(amountData);
  }
}
