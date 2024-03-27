import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../screen/expenses/i18n/expenses_key_words.dart';
import '../../screen/expenses/i18n/localizations.dart';
import '../../screen/expenses/screen_data_model/transaction.dart';

class AddTransactionDialog extends StatefulWidget {
  final Function(FinancialTransaction) onTransactionAdded;

  const AddTransactionDialog({super.key, required this.onTransactionAdded});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  TransactionType selectedType = TransactionType.income;
  IncomeType selectedIncomeType = IncomeType.passive;
  ExpenseType selectedExpenseType = ExpenseType.savings;
  DateTime currentDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final localizations = IncomeExpensesLocalizations.of(context)!;
    String userId = context.watch<FireAuthState>().userId!;

    return AlertDialog(
      title: Text(localizations.translate(ExpensesKeyWords.addTransaction)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                  labelText: localizations.translate(ExpensesKeyWords.title)),
            ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: localizations.translate(ExpensesKeyWords.amount)),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _selectDate(context),
              child: Localizations.localeOf(context) == const Locale('en')
                  ? Text(DateFormat('MM-dd-yyyy').format(currentDate.toLocal()))
                  : Text(DateFormat('dd-MM-yyyy').format(currentDate.toLocal())),
            ),
            const SizedBox(height: 10),
            DropdownButton<TransactionType>(
              value: selectedType,
              onChanged: (TransactionType? newValue) {
                setState(() {
                  selectedType = newValue!;
                });
              },
              items: TransactionType.values.map((TransactionType type) {
                return DropdownMenuItem<TransactionType>(
                  value: type,
                  child: Text(type == TransactionType.income
                      ? localizations.translate(ExpensesKeyWords.income)
                      : localizations.translate(ExpensesKeyWords.expense)),
                );
              }).toList(),
            ),
            if (selectedType == TransactionType.income)
              DropdownButton<IncomeType>(
                value: selectedIncomeType,
                onChanged: (IncomeType? newValue) {
                  setState(() {
                    selectedIncomeType = newValue!;
                  });
                },
                items: IncomeType.values.map((IncomeType type) {
                  return DropdownMenuItem<IncomeType>(
                    value: type,
                    child: Text(type == IncomeType.active
                        ? localizations.translate(ExpensesKeyWords.active)
                        : localizations.translate(ExpensesKeyWords.passive)),
                  );
                }).toList(),
              )
            else
              Container(),
            if (selectedType == TransactionType.expense)
              DropdownButton<ExpenseType>(
                value: selectedExpenseType,
                onChanged: (ExpenseType? newValue) {
                  setState(() {
                    selectedExpenseType = newValue!;
                  });
                },
                items: ExpenseType.values.map((ExpenseType type) {
                  return DropdownMenuItem<ExpenseType>(
                    value: type,
                    child: Text(type == ExpenseType.needs
                        ? localizations.translate(ExpensesKeyWords.needs)
                        : type == ExpenseType.wants
                            ? localizations.translate(ExpensesKeyWords.wants)
                            : localizations.translate(ExpensesKeyWords.savings)),
                  );
                }).toList(),
              )
            else
              Container(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(localizations.translate(ExpensesKeyWords.cancel)),
        ),
        TextButton(
          onPressed: () {
            String title = titleController.text.trim();
            double amount = double.tryParse(amountController.text.trim()) ?? 0;

            if (title.isNotEmpty && amount > 0) {
              FinancialTransaction newTransaction = FinancialTransaction(
                selectedIncomeType,
                selectedExpenseType,
                userId: userId,
                uuid: const Uuid().v4(),
                title: title,
                amount: amount,
                date: currentDate,
                type: selectedType,
              );

              widget.onTransactionAdded(newTransaction);

              Navigator.pop(context);
            }
          },
          child: Text(localizations.translate(ExpensesKeyWords.add)),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: currentDate,
        firstDate: DateTime(2015),
        lastDate: DateTime(2050));
    if (pickedDate != null && pickedDate != currentDate) {
      setState(() {
        currentDate = pickedDate;
      });
    }
  }
}
