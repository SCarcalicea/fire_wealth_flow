import 'package:flutter/material.dart';

void showSnackBar(BuildContext context, String text) {
  final snackBar = SnackBar(
    content: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
    showCloseIcon: true,
    duration: const Duration(days: 10),
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}