import 'dart:io';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as excel_pkg;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

enum ExportFormat { pdf, csv, xlsx }

class FileExportService {
  Future<String> exportExpenses({
    required List<Map<String, dynamic>> expenses,
    required ExportFormat format,
  }) async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = format.name;
    final path = '${dir.path}/expenses_$timestamp.$ext';

    switch (format) {
      case ExportFormat.pdf:
        await _writePdf(path, 'Expenses Report', _expenseTable(expenses));
      case ExportFormat.csv:
        await _writeCsv(path, _expenseRows(expenses));
      case ExportFormat.xlsx:
        await _writeXlsx(path, 'Expenses', _expenseRows(expenses));
    }
    return path;
  }

  Future<String> exportGoals({
    required List<Map<String, dynamic>> goals,
    required ExportFormat format,
  }) async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = format.name;
    final path = '${dir.path}/goals_$timestamp.$ext';

    switch (format) {
      case ExportFormat.pdf:
        await _writePdf(path, 'Goals Report', _goalTable(goals));
      case ExportFormat.csv:
        await _writeCsv(path, _goalRows(goals));
      case ExportFormat.xlsx:
        await _writeXlsx(path, 'Goals', _goalRows(goals));
    }
    return path;
  }

  Future<String> exportBudgets({
    required List<Map<String, dynamic>> budgets,
    required ExportFormat format,
  }) async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = format.name;
    final path = '${dir.path}/budgets_$timestamp.$ext';

    switch (format) {
      case ExportFormat.pdf:
        await _writePdf(path, 'Budget Report', _budgetTable(budgets));
      case ExportFormat.csv:
        await _writeCsv(path, _budgetRows(budgets));
      case ExportFormat.xlsx:
        await _writeXlsx(path, 'Budgets', _budgetRows(budgets));
    }
    return path;
  }

  Future<void> shareFile(String path) async {
    final file = XFile(path);
    await Share.shareXFiles([file], subject: 'Prime Save Report');
  }

  Future<String> generateMonthlyReportPdf({
    required List<Map<String, dynamic>> expenses,
    required List<Map<String, dynamic>> budgets,
    required List<Map<String, dynamic>> goals,
    required int month,
    required int year,
  }) async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/report_${month}_$year.pdf';

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text('Prime Save - Monthly Report',
                style: pw.TextStyle(
                    fontSize: 22, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Paragraph(
              text: '$month/$year',
              style: const pw.TextStyle(color: PdfColors.grey)),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Budget Summary'),
          ...budgets.map((b) => pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(b['label'] ?? ''),
                  pw.Text('\$${b['amount'] ?? 0}'),
                ],
              )),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Expenses'),
          _expenseTable(expenses),
          pw.SizedBox(height: 20),
          pw.Header(level: 1, text: 'Goals Progress'),
          _goalTable(goals),
        ],
      ),
    );

    final file = File(path);
    await file.writeAsBytes(await doc.save());
    return path;
  }

  List<List<String>> _expenseRows(List<Map<String, dynamic>> expenses) => [
        ['Description', 'Category', 'Amount', 'Date'],
        ...expenses.map((e) => [
              e['description']?.toString() ?? '',
              e['category']?.toString() ?? '',
              '\$${(e['amount'] ?? 0).toStringAsFixed(2)}',
              e['date']?.toString() ?? '',
            ]),
      ];

  List<List<String>> _goalRows(List<Map<String, dynamic>> goals) => [
        ['Title', 'Target', 'Current', 'Progress', 'Deadline'],
        ...goals.map((g) => [
              g['title']?.toString() ?? '',
              '\$${(g['targetAmount'] ?? 0).toStringAsFixed(2)}',
              '\$${(g['currentAmount'] ?? 0).toStringAsFixed(2)}',
              g['progress']?.toString() ?? '',
              g['deadline']?.toString() ?? '',
            ]),
      ];

  List<List<String>> _budgetRows(List<Map<String, dynamic>> budgets) => [
        ['Month', 'Budget', 'Spent', 'Remaining', 'Usage'],
        ...budgets.map((b) => [
              b['label']?.toString() ?? '',
              '\$${(b['totalBudget'] ?? 0).toStringAsFixed(2)}',
              '\$${(b['spentAmount'] ?? 0).toStringAsFixed(2)}',
              '\$${(b['remaining'] ?? 0).toStringAsFixed(2)}',
              '${b['usage'] ?? 0}%',
            ]),
      ];

  pw.Table _expenseTable(List<Map<String, dynamic>> expenses) {
    final rows = _expenseRows(expenses);
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headers: rows.first,
      data: rows.skip(1).toList(),
    );
  }

  pw.Table _goalTable(List<Map<String, dynamic>> goals) {
    final rows = _goalRows(goals);
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headers: rows.first,
      data: rows.skip(1).toList(),
    );
  }

  pw.Table _budgetTable(List<Map<String, dynamic>> budgets) {
    final rows = _budgetRows(budgets);
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headers: rows.first,
      data: rows.skip(1).toList(),
    );
  }

  Future<void> _writePdf(String path, String title, pw.Table table) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(children: [
          pw.Header(level: 0, text: title),
          pw.SizedBox(height: 16),
          table,
        ]),
      ),
    );
    final file = File(path);
    await file.writeAsBytes(await doc.save());
  }

  Future<void> _writeCsv(String path, List<List<String>> rows) async {
    final csv = const ListToCsvConverter().convert(rows);
    await File(path).writeAsString(csv);
  }

  Future<void> _writeXlsx(
      String path, String sheetName, List<List<String>> rows) async {
    final workbook = excel_pkg.Excel.createExcel();
    final sheet = workbook[sheetName];
    for (final row in rows) {
      sheet.appendRow(row.map((c) => excel_pkg.TextCellValue(c)).toList());
    }
    final bytes = workbook.encode();
    if (bytes != null) {
      await File(path).writeAsBytes(bytes);
    }
  }
}
