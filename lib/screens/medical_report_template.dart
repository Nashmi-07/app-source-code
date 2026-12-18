import 'package:flutter/material.dart';
import '../services/medical_report_pdf.dart';
import 'patient_page_ui.dart';

class MedicalReportCard extends StatefulWidget {
  final Map<String, dynamic> report;
  final bool allowDownload;
  const MedicalReportCard({super.key, required this.report, this.allowDownload = false});
  @override
  State<MedicalReportCard> createState() => _MedicalReportCardState();
}

class _MedicalReportCardState extends State<MedicalReportCard> {
  bool downloading = false;
  bool get ar => Localizations.localeOf(context).languageCode == 'ar';
  String tr(String en, String arabic) => patientTr(context, en, arabic);

  Future<void> download() async {
    if (downloading) return;
    final language = ar;
    setState(() => downloading = true);
    try {
      final saved = await MedicalReportPdf.download(MedicalReportTemplate(widget.report), language);
      if (mounted && saved) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(
          'PDF export complete. Check your downloads or chosen folder.',
          'تم تصدير التقرير. تحقق من التنزيلات أو المجلد المختار.'))));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(
        'Unable to export PDF. Check your connection and try again.',
        'تعذر تصدير التقرير. تحقق من الاتصال وحاول مجدداً.'))));
    } finally {
      if (mounted) setState(() => downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = MedicalReportTemplate(widget.report);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.monitor_heart_outlined, size: 35, color: patientPrimary),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Physiotherapy Facilities', style: TextStyle(color: patientPrimary, fontSize: 19, fontWeight: FontWeight.bold)),
              Text(MedicalReportTemplate.title(ar)),
            ])),
          ]),
          const Divider(color: patientPrimary, height: 28),
          for (final (label, value) in data.metadata(ar)) ...[
            Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
            SelectableText(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          for (final (key, en, arabic) in MedicalReportTemplate.sections) ...[
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFEAF4F1), borderRadius: BorderRadius.circular(8)),
              child: Text(tr(en, arabic), style: const TextStyle(color: patientPrimary, fontWeight: FontWeight.bold, fontSize: 16))),
            Padding(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4), child: SelectableText(MedicalReportTemplate.value(widget.report[key], ar), style: const TextStyle(fontSize: 16, height: 1.5))),
          ],
          const Divider(),
          Text(MedicalReportTemplate.confidentiality(ar), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
          const Text('Harakeh Software', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
          if (widget.allowDownload) ...[
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: downloading ? null : download,
              icon: downloading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.download_outlined),
              label: Text(downloading ? tr('Preparing PDF...', 'جاري تجهيز التقرير...') : tr('Download PDF', 'تحميل PDF'))),
            const SizedBox(height: 8),
            Text(tr('Keep downloaded medical reports in a private location.', 'احتفظ بالتقارير الطبية المحملة في مكان خاص.'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ]),
      ),
    );
  }
}
