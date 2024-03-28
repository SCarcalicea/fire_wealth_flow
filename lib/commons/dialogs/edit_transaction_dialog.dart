import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../screen/expenses/i18n/localizations.dart';
import '../../screen/expenses/i18n/expenses_key_words.dart';
import '../../screen/expenses/screen_data_model/transaction.dart';

class EditTransactionDialog extends StatefulWidget {
  final FinancialTransaction transaction;
  final Function(FinancialTransaction) onTransactionUpdated;
  final Function() onTransactionDeleted;

  const EditTransactionDialog({
    super.key,
    required this.transaction,
    required this.onTransactionUpdated,
    required this.onTransactionDeleted,
  });

  @override
  State<EditTransactionDialog> createState() => _EditTransactionDialogState();
}

class _EditTransactionDialogState extends State<EditTransactionDialog> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  TransactionType selectedType = TransactionType.expense;
  bool isTransactionTypeSelected = true;
  IncomeType selectedIncomeType = IncomeType.passive;
  ExpenseType selectedExpenseType = ExpenseType.savings;
  DateTime currentDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    titleController.text = widget.transaction.title;
    amountController.text = widget.transaction.amount.toString();
    selectedType = widget.transaction.type;
    selectedExpenseType = widget.transaction.expenseType;
    selectedIncomeType = widget.transaction.incomeType;
    currentDate = widget.transaction.date;
  }

  @override
  Widget build(BuildContext context) {

    final localizations = IncomeExpensesLocalizations.of(context)!;

    return AlertDialog(
      title: Text(localizations.translate(ExpensesKeyWords.editTransaction)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: localizations.translate(ExpensesKeyWords.title)),
            ),
            TextField(
              controller: amountController,
              decoration: InputDecoration(labelText: localizations.translate(ExpensesKeyWords.amount)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _selectDate(context),
              child: Localizations.localeOf(context) == const Locale('en')
                  ? Text(DateFormat('MM-dd-yyyy').format(currentDate.toLocal()))
                  : Text(DateFormat('dd-MM-yyyy').format(currentDate.toLocal())),
            ),
            DropdownButton<TransactionType>(
              value: selectedType,
              onChanged: (TransactionType? newValue) {
                if (newValue != null) {
                  setState(() {
                    selectedType = newValue;
                  });
                }
              },
              items:
                  TransactionType.values.map<DropdownMenuItem<TransactionType>>(
                (TransactionType value) {
                  return DropdownMenuItem<TransactionType>(
                    value: value,
                    child: Text(
                        value == TransactionType.income ? localizations.translate(ExpensesKeyWords.income) : localizations.translate(ExpensesKeyWords.expense)),
                  );
                },
              ).toList(),
            ),
            if (isTransactionTypeSelected &&
                selectedType == TransactionType.income)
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
            if (isTransactionTypeSelected &&
                selectedType == TransactionType.expense)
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
       Row(
         children: [
           TextButton(
             onPressed: () {
               Navigator.pop(context);
             },
             child: Text(localizations.translate(ExpensesKeyWords.cancel)),
           ),
           TextButton(
             onPressed: () {
               widget.onTransactionDeleted();
               Navigator.pop(context);
             },
             child: Text(localizations.translate(ExpensesKeyWords.delete)),
           ),
           TextButton(
             onPressed: () {
               String title = titleController.text.trim();
               double amount = double.tryParse(amountController.text.trim()) ?? 0;

               if (title.isNotEmpty && amount > 0) {
                 FinancialTransaction updatedTransaction = FinancialTransaction(
                   selectedIncomeType,
                   selectedExpenseType,
                   userId: widget.transaction.userId,
                   uuid: widget.transaction.uuid,
                   title: title,
                   amount: amount,
                   date: currentDate,
                   type: selectedType,
                 );

                 widget.onTransactionUpdated(updatedTransaction);

                 Navigator.pop(context);
               }
             },
             child: Text(localizations.translate(ExpensesKeyWords.update)),
           ),
         ],
       )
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
