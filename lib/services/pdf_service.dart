import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/shift.dart';

/// Version 3 — Export shifts to a PDF (preview / print / share).
class PdfService {
  static Future<void> exportShifts(List<Shift> shifts) async {
    final doc = pw.Document();
    final df = DateFormat('EEE, d MMM yyyy');
    final total = shifts.fold(0.0, (s, e) => s + e.workedHours);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(level: 0, child: pw.Text('Work Shifts Report')),
          pw.Text('Generated: ${DateFormat('d MMM yyyy, HH:mm').format(DateTime.now())}'),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headers: const ['Date', 'Start', 'End', 'Break','Paid hrs', 'Note'],
            data: shifts
                .map((s) => [
                      df.format(s.date),
                      _fmt(s.start),
                      _fmt(s.end),
                      '${s.breakMinutes}m',
                      s.workedHours.toStringAsFixed(2),
                      s.note,
                    ])
                .toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Total shifts: ${shifts.length}'),
          pw.Text('Total hours: ${total.toStringAsFixed(2)}',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );

    // Opens the native preview sheet where the user can print or share.
    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  static String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
