import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import '../config/constants.dart';

class ExportService {
  static final ExportService _instance = ExportService._();
  factory ExportService() => _instance;
  ExportService._();

  /// Escapes HTML special characters to prevent XSS and malformed HTML.
  static String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  Future<void> exportHtml(String title, List<String> headers, List<List<String>> rows, {String? subtitle}) async {
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final htmlContent = StringBuffer()
      ..write('<!DOCTYPE html><html><head><meta charset="utf-8">')
      ..write('<title>${_escapeHtml(title)} - FitnessCenter</title>')
      ..write('<style>')
      ..write('*{margin:0;padding:0;box-sizing:border-box}')
      ..write('body{font-family:"Segoe UI",Tahoma,sans-serif;background:#06080D;color:#F0F2F5;padding:40px}')
      ..write('.header{text-align:center;margin-bottom:32px}')
      ..write('.header h1{font-size:24px;color:#34D399;letter-spacing:-0.5px}')
      ..write('.header p{color:#9CA3AF;font-size:12px;margin-top:6px}')
      ..write('.badge{display:inline-block;padding:4px 12px;border-radius:6px;font-size:10px;font-weight:600;letter-spacing:0.5px;margin:8px 4px}')
      ..write('.badge-green{background:rgba(52,211,153,0.15);color:#34D399;border:1px solid rgba(52,211,153,0.3)}')
      ..write('.badge-blue{background:rgba(96,165,250,0.15);color:#60A5FA;border:1px solid rgba(96,165,250,0.3)}')
      ..write('table{width:100%;border-collapse:collapse;margin-top:20px}')
      ..write('th{background:linear-gradient(135deg,#34D399,#10B981);color:#000;padding:10px 14px;text-align:left;font-size:11px;font-weight:700;letter-spacing:0.5px;text-transform:uppercase}')
      ..write('td{padding:8px 14px;border-bottom:1px solid rgba(255,255,255,0.06);font-size:12px;color:#D1D5DB}')
      ..write('tr:hover td{background:rgba(52,211,153,0.05)}')
      ..write('.footer{text-align:center;margin-top:24px;color:#6B7280;font-size:10px}')
      ..write('</style></head><body>')
      ..write('<div class="header">')
      ..write('<h1>${_escapeHtml(title)}</h1>')
      ..write('<p>${subtitle != null ? _escapeHtml(subtitle) : "FitnessCenter v$appVersion"} &bull; Generated $dateStr</p>')
      ..write('<div><span class="badge badge-green">$currencyCode</span><span class="badge badge-blue">${rows.length} records</span></div>')
      ..write('</div>')
      ..write('<table><thead><tr>');
    for (final h in headers) {
      htmlContent.write('<th>${_escapeHtml(h)}</th>');
    }
    htmlContent.write('</tr></thead><tbody>');
    for (final row in rows) {
      htmlContent.write('<tr>');
      for (final cell in row) {
        htmlContent.write('<td>${_escapeHtml(cell)}</td>');
      }
      htmlContent.write('</tr>');
    }
    htmlContent.write('</tbody></table>');
    htmlContent.write('<div class="footer">FitnessCenter v$appVersion &bull; $currencyCode</div>');
    htmlContent.write('</body></html>');

    final filename = '${title}_$dateStr.html';
    await saveToFile(filename, htmlContent.toString(), 'text/html');
  }

  Future<void> exportCsv(String title, List<String> headers, List<List<String>> rows) async {
    final rowsWithHeader = [headers, ...rows];
    final csvData = const ListToCsvConverter().convert(rowsWithHeader);
    
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final filename = '${title}_$dateStr.csv';
    
    await saveToFile(filename, csvData, 'text/csv');
  }

  Future<void> exportPdf(String title, List<String> headers, List<List<String>> rows, {String? subtitle}) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromInt(0xFF10B981),
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                '${subtitle ?? "FitnessCenter v$appVersion"} • Generated $dateStr',
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColor.fromInt(0xFF9CA3AF),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Row(
                children: [
                  _buildPdfBadge('$currencyCode', PdfColor.fromInt(0xFF10B981)),
                  pw.SizedBox(width: 8),
                  _buildPdfBadge('${rows.length} records', PdfColor.fromInt(0xFF3B82F6)),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Table.fromTextArray(
                context: context,
                data: rows,
                headers: headers,
                headerStyle: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(0xFF000000),
                ),
                headerDecoration: pw.BoxDecoration(
                  gradient: pw.LinearGradient(
                    colors: [
                      PdfColor.fromInt(0xFF34D399),
                      PdfColor.fromInt(0xFF10B981),
                    ],
                  ),
                ),
                cellStyle: pw.TextStyle(fontSize: 10),
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                },
                cellPadding: const pw.EdgeInsets.all(8),
                rowDecoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: PdfColor.fromInt(0xFF252B36),
                    width: 0.5,
                  ),
                ),
              ),
              pw.SizedBox(height: 24),
              pw.Center(
                child: pw.Text(
                  'FitnessCenter v$appVersion • $currencyCode',
                  style: pw.TextStyle(
                    fontSize: 8,
                    color: PdfColor.fromInt(0xFF6B7280),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final filename = '${title}_$dateStr.pdf';
    final bytes = await pdf.save();
    await saveToFileBytes(filename, bytes, 'application/pdf');
  }

  pw.Widget _buildPdfBadge(String text, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: pw.BoxDecoration(
        color: color,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: color),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    );
  }

  Future<void> exportExcel(String title, List<String> headers, List<List<String>> rows, {String? subtitle}) async {
    final workbook = xlsio.Workbook();
    final sheet = workbook.worksheets[0];
    
    // Set header style
    final headerStyle = workbook.styles.add('headerStyle');
    headerStyle.backColor = '#10B981';
    headerStyle.fontColor = '#FFFFFF';
    headerStyle.bold = true;
    headerStyle.fontSize = 11;
    headerStyle.hAlign = xlsio.HAlignType.left;
    
    // Set cell style
    final cellStyle = workbook.styles.add('cellStyle');
    cellStyle.fontSize = 10;
    
    // Write headers
    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.getRangeByIndex(1, i + 1);
      cell.setText(headers[i]);
      cell.cellStyle = headerStyle;
    }
    
    // Write data
    for (var row = 0; row < rows.length; row++) {
      for (var col = 0; col < rows[row].length; col++) {
        final cell = sheet.getRangeByIndex(row + 2, col + 1);
        cell.setText(rows[row][col]);
        cell.cellStyle = cellStyle;
      }
    }
    
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final filename = '${title}_$dateStr.xlsx';
    
    final bytes = workbook.saveAsStream();
    workbook.dispose();
    
    await saveToFileBytes(filename, bytes, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
  }

  Future<void> saveToFile(String filename, String content, String mimeType) async {
    try {
      if (kIsWeb) {
        // For web, use share_plus which handles downloads
        final bytes = Uint8List.fromList(content.codeUnits);
        await Share.shareXFiles([XFile.fromData(bytes, name: filename, mimeType: mimeType)], text: 'Exported from FitnessCenter');
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$filename');
        await file.writeAsString(content);
        
        // Share the file
        await Share.shareXFiles([XFile(file.path)], text: 'Exported from FitnessCenter');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveToFileBytes(String filename, List<int> bytes, String mimeType) async {
    try {
      if (kIsWeb) {
        // For web, use share_plus which handles downloads
        await Share.shareXFiles([XFile.fromData(Uint8List.fromList(bytes), name: filename, mimeType: mimeType)], text: 'Exported from FitnessCenter');
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$filename');
        await file.writeAsBytes(bytes);
        
        // Share the file
        await Share.shareXFiles([XFile(file.path)], text: 'Exported from FitnessCenter');
      }
    } catch (e) {
      rethrow;
    }
  }
}
