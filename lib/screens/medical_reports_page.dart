import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/patient_api.dart';
import 'patient_page_ui.dart';
import 'medical_report_template.dart';

class MedicalReportsPage extends StatefulWidget {
  final PatientApi api;
  const MedicalReportsPage({super.key, required this.api});
  @override
  State<MedicalReportsPage> createState() => _MedicalReportsPageState();
}

class _MedicalReportsPageState extends State<MedicalReportsPage> {
  late Future<List<Map<String, dynamic>>> reports;
  String tr(String en, String ar) => patientTr(context, en, ar);
  @override
  void initState() { super.initState(); reports = loadReports(); }

  Future<List<Map<String, dynamic>>> loadReports() async {
    final rows = await widget.api.reports();
    if (rows.isEmpty) return rows;
    final profile = await ApiService.getProfile(widget.api.token);
    final name = [profile['first_name'], profile['last_name']]
        .whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).join(' ');
    return [for (final row in rows) {...row, 'patient_name': name}];
  }

  void refresh() => setState(() => reports = loadReports());
  @override
  Widget build(BuildContext context) => PatientPage(title: tr('Medical Reports', 'التقارير الطبية'), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    OutlinedButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh), label: Text(tr('Refresh', 'تحديث'))),
    const SizedBox(height: 16),
    FutureBuilder<List<Map<String, dynamic>>>(future: reports, builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (snap.hasError) return PatientLoadError(message: patientError(snap.error!, Localizations.localeOf(context).languageCode == 'ar'), retry: refresh);
      final rows = snap.data ?? [];
      if (rows.isEmpty) return PatientNotice(icon: Icons.description_outlined, title: tr('No medical reports yet', 'لا توجد تقارير طبية بعد'), description: tr('Reports created by your doctor will appear here.', 'ستظهر هنا التقارير التي يكتبها طبيبك.'));
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final row in rows) MedicalReportCard(key: ValueKey(row['report_id']), report: row, allowDownload: true),
      ]);
    }),
  ]));
}
