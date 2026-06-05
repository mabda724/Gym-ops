import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../config/constants.dart';

class ExportService {
  static final ExportService _instance = ExportService._();
  factory ExportService() => _instance;
  ExportService._();

  void exportHtml(String title, List<String> headers, List<List<String>> rows, {String? subtitle}) {
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final htmlContent = StringBuffer()
      ..write('<!DOCTYPE html><html><head><meta charset="utf-8">')
      ..write('<title>$title - FitnessCenter</title>')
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
      ..write('<h1>$title</h1>')
      ..write('<p>${subtitle ?? "FitnessCenter v$appVersion"} &bull; Generated $dateStr</p>')
      ..write('<div><span class="badge badge-green">$currencyCode</span><span class="badge badge-blue">${rows.length} records</span></div>')
      ..write('</div>')
      ..write('<table><thead><tr>');
    for (final h in headers) {
      htmlContent.write('<th>$h</th>');
    }
    htmlContent.write('</tr></thead><tbody>');
    for (final row in rows) {
      htmlContent.write('<tr>');
      for (final cell in row) {
        htmlContent.write('<td>$cell</td>');
      }
      htmlContent.write('</tr>');
    }
    htmlContent.write('</tbody></table>');
    htmlContent.write('<div class="footer">FitnessCenter v$appVersion &bull; $currencyCode</div>');
    htmlContent.write('</body></html>');

    debugPrint('Export HTML: $title ($dateStr) - ${rows.length} rows');
  }

  void exportCsv(String title, List<String> headers, List<List<String>> rows) {
    final buffer = StringBuffer();
    buffer.writeln(headers.join(','));
    for (final row in rows) {
      buffer.writeln(row.map((cell) => '"$cell"').join(','));
    }
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    debugPrint('Export CSV: $title-$dateStr.csv - ${rows.length} rows');
  }

  void saveToFile(String filename, String content, String mimeType) {
    debugPrint('Save file: $filename ($mimeType) - ${content.length} chars');
  }
}
