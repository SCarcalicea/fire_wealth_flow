import 'package:file_picker/file_picker.dart';
import 'package:fire_wealth_flow/services/ai_import_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final AiImportService _importService = AiImportService();
  List<ImportedTransaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _pickAndParseFile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'csv', 'txt'],
        withData:
            true, // Important for web/desktop if strictly needed, but handy
      );

      if (result != null && result.files.isNotEmpty) {
        final transactions =
            await _importService.parseWithGemini(result.files.first);
        setState(() {
          _transactions = transactions;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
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
          if (_transactions.isEmpty && !_isLoading)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.upload_file, size: 64, color: theme.primaryColor),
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
                      final isExpense = tx.amount < 0;
                      return ListTile(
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
                          tx.description,
                          style: GoogleFonts.sourceCodePro(
                              fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${tx.date.toString().substring(0, 10)} • ${tx.category ?? "Uncategorized"}',
                          style: GoogleFonts.sourceCodePro(fontSize: 12),
                        ),
                        trailing: Text(
                          tx.amount.toStringAsFixed(2),
                          style: GoogleFonts.sourceCodePro(
                            fontWeight: FontWeight.bold,
                            color: isExpense ? Colors.red : Colors.green,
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
                      onPressed: () {
                        // TODO: Implement Save
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Saving not implemented yet')),
                        );
                      },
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
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: theme.primaryColor),
                    const SizedBox(height: 16),
                    Text(
                      'Analyzing with Gemini...',
                      style: GoogleFonts.permanentMarker(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
