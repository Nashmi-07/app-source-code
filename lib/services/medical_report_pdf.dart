import 'package:flutter/foundation.dart';
import 'package:file_saver/file_saver.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

// Shared report data and labels, used by the screen and the exported PDF.
class MedicalReportTemplate {
  final Map<String, dynamic> report;
  const MedicalReportTemplate(this.report);

  static String value(dynamic value, bool ar) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? (ar ? 'غير متوفر' : 'Not provided') : text;
  }

  static const sections = [
    ('diagnosis', '01 — Diagnosis', '01 — التشخيص'),
    ('treatment', '02 — Treatment', '02 — العلاج'),
    ('recommendations', '03 — Recommendations', '03 — التوصيات'),
  ];

  String get reference => 'MR-${report['report_id'].toString().padLeft(4, '0')}';

  List<(String, String)> metadata(bool ar) => [
    (ar ? 'رقم التقرير' : 'Report ID', reference),
    (ar ? 'تاريخ التقرير' : 'Report date', value(report['report_date'], ar)),
    (ar ? 'اسم المريض' : 'Patient name', value(report['patient_name'], ar)),
    (ar ? 'أخصائي العلاج الطبيعي' : 'Physiotherapist', value(report['doctor_name'], ar)),
  ];

  static String title(bool ar) => ar ? 'تقرير العلاج الطبيعي' : 'Physiotherapy Medical Report';
  static String confidentiality(bool ar) => ar ? 'سجل طبي سري' : 'Confidential medical record';
}

class MedicalReportPdf {
  static const _teal = PdfColor.fromInt(0xFF087E76);
  static const _muted = PdfColor.fromInt(0xFF536363);
  static const _pale = PdfColor.fromInt(0xFFEAF4F1);

  static pw.TextDirection _direction(String text, bool ar) {
    // Detect the first strong Arabic or Latin letter, not the UI language alone.
    final match = RegExp(r'[A-Za-z\u0621-\u064A\u066E-\u06D3\u0750-\u077F\u08A0-\u08FF]').firstMatch(text);
    if (match == null) return ar ? pw.TextDirection.rtl : pw.TextDirection.ltr;
    return RegExp(r'[A-Za-z]').hasMatch(match.group(0)!)
        ? pw.TextDirection.ltr : pw.TextDirection.rtl;
  }

  static Future<Uint8List> build(MedicalReportTemplate data, bool ar) async {
    // These calls download font files only, never report content.
    final base = await PdfGoogleFonts.notoSansRegular();
    final bold = await PdfGoogleFonts.notoSansBold();
    final arabic = await PdfGoogleFonts.notoSansArabicRegular();
    final arabicBold = await PdfGoogleFonts.notoSansArabicBold();
    final doc = pw.Document();
    final direction = ar ? pw.TextDirection.rtl : pw.TextDirection.ltr;
    final theme = pw.ThemeData.withFont(base: base, bold: bold, fontFallback: [arabic]);

    pw.Text text(String s, {double size = 11, bool strong = false,
        PdfColor color = PdfColors.black, bool span = false}) {
      final d = _direction(s, ar);
      final isRtl = d == pw.TextDirection.rtl;
      return pw.Text(s, textDirection: d,
        textAlign: ar ? pw.TextAlign.right : pw.TextAlign.left,
        overflow: span ? pw.TextOverflow.span : pw.TextOverflow.visible,
        style: pw.TextStyle(font: isRtl ? (strong ? arabicBold : arabic) : (strong ? bold : base),
          fontFallback: [base, arabic], fontSize: size, color: color));
    }

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(38),
      theme: theme,
      textDirection: direction,
      maxPages: 50,
      header: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          text('Physiotherapy Facilities', size: 22, strong: true, color: _teal),
          text(MedicalReportTemplate.title(ar), size: 13, color: _muted),
          pw.Divider(color: _teal, thickness: 1.4),
          pw.SizedBox(height: 12),
        ],
      ),
      footer: (context) => pw.Column(children: [
        pw.Divider(color: _teal),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          text(MedicalReportTemplate.confidentiality(ar), size: 9, color: _muted),
          text('${context.pageNumber} / ${context.pagesCount}', size: 9, color: _muted),
        ]),
        text('Harakeh Software', size: 9, color: _muted),
      ]),
      build: (_) => [
        for (final (label, value) in data.metadata(ar)) ...[
          text(label, size: 10, strong: true, color: _muted),
          text(value, size: 12, strong: true),
          pw.SizedBox(height: 8),
        ],
        pw.SizedBox(height: 12),
        for (final (key, en, arabicLabel) in MedicalReportTemplate.sections) ...[
          pw.Container(width: double.infinity, color: _pale,
            padding: const pw.EdgeInsets.all(9),
            child: text(ar ? arabicLabel : en, size: 13, strong: true, color: _teal)),
          pw.SizedBox(height: 8),
          text(MedicalReportTemplate.value(data.report[key], ar), span: true),
          pw.SizedBox(height: 18),
        ],
      ],
    ));
    return doc.save();
  }

  static Future<bool> download(MedicalReportTemplate data, bool ar) async {
    final bytes = await build(data, ar);
    final name = 'Medical_Report_${data.reference}';
    if (kIsWeb) {
      await FileSaver.instance.saveFile(name: name, bytes: bytes,
        fileExtension: 'pdf', mimeType: MimeType.pdf);
      return true;
    }
    // Native Save As lets the patient choose where the private PDF is stored.
    final path = await FileSaver.instance.saveAs(name: name, bytes: bytes,
      fileExtension: 'pdf', mimeType: MimeType.pdf);
    return path != null && path.isNotEmpty;
  }
}
