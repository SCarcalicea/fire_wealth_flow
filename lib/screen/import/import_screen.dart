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
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final AiImportService _importService = AiImportService();
  List<FinancialTransaction> _allTransactions = [];
  List<FinancialTransaction> _transactions = [];
  final Map<String, bool> _subscriptionFlags = {};
  String? _error;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _selectedDateRange = _getDefaultRange();
  }

  DateTimeRange _getDefaultRange() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfNextMonth = DateTime(now.year, now.month + 1, 1);
    final endOfMonth = startOfNextMonth.subtract(const Duration(days: 1));
    return DateTimeRange(start: startOfMonth, end: endOfMonth);
  }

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
      _allTransactions = List.of(newTransactions);
      _applyCurrentFilter();
    });
  }

  void _applyCurrentFilter() {
    if (_selectedDateRange == null) {
      _transactions = List.of(_allTransactions);
      return;
    }

    final start = DateTime(_selectedDateRange!.start.year,
        _selectedDateRange!.start.month, _selectedDateRange!.start.day);
    final end = DateTime(_selectedDateRange!.end.year,
        _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);

    _transactions = _allTransactions
        .where((tx) => !tx.date.isBefore(start) && !tx.date.isAfter(end))
        .toList();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final DateTimeRange initialRange = _selectedDateRange ?? _getDefaultRange();

    DateTime firstDate = DateTime(now.year - 5, 1, 1);
    DateTime lastDate = DateTime(now.year + 5, 12, 31);

    if (_allTransactions.isNotEmpty) {
      final sortedDates = _allTransactions.map((tx) => tx.date).toList()
        ..sort();
      final oldest = sortedDates.first;
      final newest = sortedDates.last;
      if (oldest.isBefore(firstDate)) {
        firstDate = oldest;
      }
      if (newest.isAfter(lastDate)) {
        lastDate = newest;
      }
    }

    if (initialRange.start.isBefore(firstDate)) {
      firstDate = initialRange.start;
    }
    if (initialRange.end.isAfter(lastDate)) {
      lastDate = initialRange.end;
    }

    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialRange,
      helpText: 'Select period to keep',
    );

    if (!mounted) return;

    if (pickedRange != null) {
      setState(() {
        _selectedDateRange = pickedRange;
        _applyCurrentFilter();
      });
    }
  }

  void _resetDateFilter() {
    setState(() {
      _selectedDateRange = _getDefaultRange();
      _applyCurrentFilter();
    });
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date.toLocal());
  }

  String _selectedPeriodLabel() {
    if (_selectedDateRange == null) {
      return 'All transactions';
    }
    return '${_formatDate(_selectedDateRange!.start)} - '
        '${_formatDate(_selectedDateRange!.end)}';
  }

  Widget _buildPeriodSelector({bool centerAligned = false}) {
    final localizations = IncomeExpensesLocalizations.of(context)!;
    final theme = Theme.of(context);
    final alignment =
        centerAligned ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centerAligned ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          localizations.translate(ExpensesKeyWords.intervalHint),
          style:
              theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          textAlign: textAlign,
        ),
        const SizedBox(height: 8),
        Card(
          child: SizedBox(
            width: centerAligned ? 260 : double.infinity,
            child: TextButton(
              onPressed: _pickDateRange,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        _selectedPeriodLabel(),
                        textAlign: TextAlign.left,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.calendar_today_outlined, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _resetDateFilter,
          icon: const Icon(Icons.restart_alt, size: 18),
          label: const Text('Reset to Current Month'),
        ),
      ],
    );
  }

  void _showEditDialog(FinancialTransaction transaction) {
    showDialog(
      context: context,
      builder: (context) => EditTransactionDialog(
        transaction: transaction,
        onTransactionUpdated: (updatedTransaction) {
          setState(() {
            final index =
                _allTransactions.indexWhere((t) => t.uuid == transaction.uuid);
            if (index != -1) {
              _allTransactions[index] = updatedTransaction;
              _applyCurrentFilter();
            }
          });
        },
        onTransactionDeleted: () {
          setState(() {
            _allTransactions.removeWhere((t) => t.uuid == transaction.uuid);
            _subscriptionFlags.remove(transaction.uuid);
            _applyCurrentFilter();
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
        _allTransactions.clear();
        _transactions.clear();
        _subscriptionFlags.clear();
        _selectedDateRange = _getDefaultRange();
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
          if (_allTransactions.isEmpty)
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
                  const SizedBox(height: 32),
                  _buildPeriodSelector(centerAligned: true),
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
          if (_allTransactions.isNotEmpty)
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedDateRange != null
                                  ? 'Keeping ${_transactions.length} of ${_allTransactions.length} transactions'
                                  : 'Found ${_allTransactions.length} transactions',
                              style: theme.textTheme.titleMedium,
                            ),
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
                      const SizedBox(height: 12),
                      _buildPeriodSelector(),
                    ],
                  ),
                ),
                Expanded(
                  child: _transactions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.filter_alt_off, size: 48),
                              const SizedBox(height: 12),
                              const Text('No transactions in this period'),
                              TextButton(
                                onPressed: _pickDateRange,
                                child: const Text('Select Different Period'),
                              ),
                              TextButton(
                                onPressed: _resetDateFilter,
                                child: const Text('Reset to Current Month'),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: _transactions.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final tx = _transactions[index];
                            final isExpense =
                                tx.type == TransactionType.expense;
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
                                    color:
                                        isExpense ? Colors.red : Colors.green,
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
                                      style: GoogleFonts.sourceCodePro(
                                          fontSize: 12),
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
                                        color: isExpense
                                            ? Colors.red
                                            : Colors.green,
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
                      onPressed:
                          _transactions.isEmpty ? null : _saveAllTransactions,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _selectedDateRange != null
                              ? 'Save ${_transactions.length} Selected'
                              : 'Save All Transactions',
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
