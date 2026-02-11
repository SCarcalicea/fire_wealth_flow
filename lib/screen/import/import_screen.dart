import 'package:file_picker/file_picker.dart';
import 'package:fire_wealth_flow/commons/dialogs/edit_transaction_dialog.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_data_model/transaction.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/expenses_key_words.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:fire_wealth_flow/services/ai_import_service.dart';
import 'package:fire_wealth_flow/navigation/page_content_builder_impl.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final AiImportService _importService = AiImportService();
  List<FinancialTransaction> _transactions = [];
  final Map<String, bool> _subscriptionFlags = {};
  String? _error;

  Future<void> _showLoadingDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                    color: Theme.of(context).primaryColor),
                const SizedBox(height: 16),
                Text(
                  IncomeExpensesLocalizations.of(context)!
                      .translate(ExpensesKeyWords.processingMessage),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.permanentMarker(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _hideLoadingDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> _pickAndParseFile() async {
    setState(() {
      _error = null;
    });

    bool isLoadingDialogShown = false;

    try {
      // Limit Check - Check BEFORE picking file
      final authState = context.read<FireAuthState>();
      final userSettings = authState.userSettings;

      if (userSettings != null) {
        final now = DateTime.now();
        final lastUpload = userSettings.lastUploadDate;

        // Check for month reset
        if (lastUpload == null ||
            lastUpload.month != now.month ||
            lastUpload.year != now.year) {
          if (userSettings.uploadCount > 0) {
            userSettings.uploadCount = 0;
          }
        }

        if (userSettings.uploadCount >= 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(IncomeExpensesLocalizations.of(context)!
                    .translate(ExpensesKeyWords.uploadLimitReached))),
          );
          return;
        }
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'csv'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Validation: Max 500KB
        const maxFileSize = 512000; // 500KB in bytes
        if (file.size > maxFileSize) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(IncomeExpensesLocalizations.of(context)!
                    .translate(ExpensesKeyWords.fileSizeLimitExceeded))),
          );
          return;
        }

        _showLoadingDialog();
        isLoadingDialogShown = true;

        final importedTransactions = await _importService.parseWithGemini(file);
        _convertToFinancialTransactions(importedTransactions);

        // Update User Upload Count immediately after successful parse
        if (userSettings != null) {
          userSettings.uploadCount += 1;
          userSettings.lastUploadDate = DateTime.now();
          await authState.update(userSettings);
        }
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted && isLoadingDialogShown) {
        _hideLoadingDialog();
      }
    }
  }

  void _convertToFinancialTransactions(
      List<ImportedTransaction> importedTransactions) {
    if (!mounted) return;
    final userId = context.read<FireAuthState>().userId!;
    _subscriptionFlags.clear();
    final newTransactions = importedTransactions.map((tx) {
      final isExpense = tx.amount < 0;
      final transaction = FinancialTransaction(
        IncomeType.active, // Default
        ExpenseType.needs, // Default
        uuid: const Uuid().v4(),
        title: tx.description,
        amount: tx.amount.abs(),
        date: tx.date,
        type: isExpense ? TransactionType.expense : TransactionType.income,
        userId: userId,
      );
      _subscriptionFlags[transaction.uuid] = tx.isSubscription == true;
      return transaction;
    }).toList();

    setState(() {
      _transactions = newTransactions;
    });
  }

  void _showEditDialog(FinancialTransaction transaction) {
    showDialog(
      context: context,
      builder: (context) => EditTransactionDialog(
        transaction: transaction,
        onTransactionUpdated: (updatedTransaction) {
          setState(() {
            final index =
                _transactions.indexWhere((t) => t.uuid == transaction.uuid);
            if (index != -1) {
              _transactions[index] = updatedTransaction;
            }
          });
        },
        onTransactionDeleted: () {
          setState(() {
            _transactions.removeWhere((t) => t.uuid == transaction.uuid);
            _subscriptionFlags.remove(transaction.uuid);
          });
        },
      ),
    );
  }

  Future<void> _saveAllTransactions() async {
    if (_transactions.isEmpty) return;
    final expenseState = context.read<IncomeExpensesState>();

    _showLoadingDialog();

    try {
      // Save all transactions sequentially or in parallel.
      // Parallel is faster but let's stick to future.wait
      await Future.wait(
          _transactions.map((tx) => expenseState.create(tx)).toList());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Successfully saved ${_transactions.length} items')),
      );

      setState(() {
        _transactions.clear();
        _subscriptionFlags.clear();
      });

      // Navigate to Income and Expenses screen
      if (mounted) {
        context.read<PageContentBuilderImpl>().handleScreenChanged(1);
        if (Navigator.canPop(context)) {
          // Navigator.pop(context); // This might pop the dashboard if not careful, but likely correct context
          // Wait, we pushed a route to get here? Or is it a tab switch?
          // If it's a tab switch, we don't pop.
          // The previous code had `Navigator.pop(context)` attempting to close the screen if it was pushed.
          // If we are in the main navigation shell, we just switch tab.
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving transactions: $e')),
      );
    } finally {
      if (mounted) {
        _hideLoadingDialog();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Import Transactions',
          style: theme.textTheme.displaySmall?.copyWith(fontSize: 24),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          if (_transactions.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hub, size: 64, color: theme.primaryColor),
                  const SizedBox(height: 16),
                  Text(
                    'Import Bank Statement',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Supports PDF & CSV via Gemini AI',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: _pickAndParseFile,
                    icon: const Icon(Icons.add),
                    label: Text(
                      'Select File',
                      style: GoogleFonts.permanentMarker(),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Error: $_error',
                        style: TextStyle(color: theme.colorScheme.error),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          if (_transactions.isNotEmpty)
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Found ${_transactions.length} transactions',
                        style: theme.textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: _pickAndParseFile,
                        child: Text(
                          'Scan Another',
                          style: GoogleFonts.sourceCodePro(
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: _transactions.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final tx = _transactions[index];
                      final isExpense = tx.type == TransactionType.expense;
                      final isSubscription =
                          _subscriptionFlags[tx.uuid] == true;
                      return Card(
                        color: isSubscription
                            ? Colors.red.withValues(alpha: 0.1)
                            : null,
                        child: ListTile(
                          onTap: () => _showEditDialog(tx),
                          leading: CircleAvatar(
                            backgroundColor: isExpense
                                ? Colors.red.withValues(alpha: 0.1)
                                : Colors.green.withValues(alpha: 0.1),
                            child: Icon(
                              isExpense
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: isExpense ? Colors.red : Colors.green,
                            ),
                          ),
                          title: Text(
                            tx.title,
                            style: GoogleFonts.sourceCodePro(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${tx.date.toString().substring(0, 10)} • ${tx.type.name.toUpperCase()}',
                                style: GoogleFonts.sourceCodePro(fontSize: 12),
                              ),
                              if (isSubscription)
                                Text(
                                  IncomeExpensesLocalizations.of(context)!
                                      .translate(ExpensesKeyWords
                                          .potentialSubscription),
                                  style: GoogleFonts.sourceCodePro(
                                      fontSize: 12, color: Colors.red),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tx.amount.toStringAsFixed(2),
                                style: GoogleFonts.sourceCodePro(
                                  fontWeight: FontWeight.bold,
                                  color: isExpense ? Colors.red : Colors.green,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.edit, size: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saveAllTransactions,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Save All Transactions',
                          style: GoogleFonts.permanentMarker(fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
