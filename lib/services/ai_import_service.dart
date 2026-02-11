import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_vertexai/firebase_vertexai.dart';
import 'package:mime/mime.dart';

class AiImportService {
  late final GenerativeModel _model;

  AiImportService() {
    // using gemini-1.5-flash for speed and stability as base.
    // Can be switched to 'gemini-1.5-pro' or 'gemini-3.0-pro-preview' (if available).
    // Using FirebaseVertexAI for now, ignoring deprecation as migration requires package switch.
    // ignore: deprecated_member_use
    // Updated to gemini-2.5-flash as per user request (2.0 deprecation).
    _model = FirebaseVertexAI.instance.generativeModel(
      model: 'gemini-2.5-flash',
      systemInstruction: Content.system(
          'You are a financial data assistant. Extract all financial transactions from the attached document. '
          'Return a JSON array where each object has: '
          '"date" (ISO8601 YYYY-MM-DD), '
          '"description" (string), '
          '"amount" (number, use negative for expenses/withdrawals, positive for deposits/income), '
          '"category" (guess a short category string based on description, e.g., "Groceries", "Salary", "Transfer"), '
          '"isSubscription" (boolean, true if the transaction looks like a recurring subscription). '
          'Strictly return ONLY the JSON array. Ignore balances, headers, or footer text.'),
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.2, // Low temperature for factual extraction
      ),
    );
  }

  /// Parses a file (PDF, CSV, Image) and extracts financial transactions.
  Future<List<ImportedTransaction>> parseWithGemini(PlatformFile file) async {
    if (file.bytes == null && file.path == null) {
      throw Exception('File content is empty');
    }

    final mimeType = lookupMimeType(file.name) ?? 'application/pdf';
    final Uint8List bytes = file.bytes ?? await _readFileBytes(file.path!);

    final prompt = Content.multi([
      InlineDataPart(mimeType, bytes),
    ]);

    try {
      final response = await _model.generateContent([prompt]);
      final text = response.text;

      if (text == null) {
        return [];
      }

      // Sanitize response if it contains markdown code blocks
      final jsonString = _sanitizeJson(text);

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((e) => ImportedTransaction.fromJson(e)).toList();
    } catch (e) {
      // ignore: avoid_print
      print('Gemini parsing error: $e');
      rethrow;
    }
  }

  Future<Uint8List> _readFileBytes(String path) async {
    return File(path).readAsBytes();
  }

  String _sanitizeJson(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.replaceAll('```json', '').replaceAll('```', '');
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceAll('```', '');
    }
    return cleaned.trim();
  }
}

class ImportedTransaction {
  final DateTime date;
  final String description;
  final double amount;
  final String? category;
  final bool? isSubscription;

  ImportedTransaction({
    required this.date,
    required this.description,
    required this.amount,
    this.category,
    this.isSubscription,
  });

  factory ImportedTransaction.fromJson(Map<String, dynamic> json) {
    return ImportedTransaction(
      date: DateTime.parse(json['date']),
      description: json['description'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      category: json['category'],
      isSubscription: json['isSubscription'] == true,
    );
  }
}
