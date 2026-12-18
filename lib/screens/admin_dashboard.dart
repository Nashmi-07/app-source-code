import 'package:flutter/material.dart';
import '../services/admin_api.dart';
import 'admin_pages.dart';
import 'patient_page_ui.dart';

class AdminDashboard extends StatefulWidget {
  final String fullName, token;
  final VoidCallback? onProfile;
  const AdminDashboard({super.key, required this.fullName, required this.token, required this.onProfile});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late Future<Map<String,dynamic>> summary;
  AdminApi get api => AdminApi(widget.token);
  @override
  void initState() { super.initState(); summary = api.request('GET', '/summary'); }
  void refresh() => setState(() => summary = api.request('GET', '/summary'));
  Future<void> open(String section) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminListPage(api: api, section: section)));
    if (mounted) refresh();
  }
  @override
  Widget build(BuildContext context) {
    String tr(String en, String ar) => patientTr(context, en, ar);
    Widget menu(String title, IconData icon, VoidCallback? action) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OutlinedButton.icon(onPressed: action, icon: Icon(icon), label: Text(title),
        style: OutlinedButton.styleFrom(alignment: AlignmentDirectional.centerStart, backgroundColor: Colors.white, padding: const EdgeInsets.all(18))),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('Welcome, ${widget.fullName}!', 'أهلاً بك، ${widget.fullName}!'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      FutureBuilder<Map<String,dynamic>>(future: summary, builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return PatientLoadError(message: adminError(snap.error!, Localizations.localeOf(context).languageCode == 'ar'), retry: refresh);
        final s = snap.data!;
        return Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: patientPrimary, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(tr('Clinic overview', 'نظرة عامة على العيادة'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final item in [(tr('Doctors','الأطباء'),'doctors'),(tr('Patients','المرضى'),'patients'),(tr('Pending bookings','الحجوزات المعلقة'),'pending'),(tr('Confirmed bookings','الحجوزات المؤكدة'),'confirmed')])
            Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(item.$1, style: const TextStyle(color: Colors.white))), Text('${s[item.$2]}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))])),
        ]));
      }),
      const SizedBox(height: 20),
      menu(tr('Manage Doctors','إدارة الأطباء'), Icons.medical_services_outlined, () => open('doctors')),
      menu(tr('Manage Patients','إدارة المرضى'), Icons.people_outline, () => open('patients')),
      menu(tr('All Appointments','جميع المواعيد'), Icons.calendar_month_outlined, () => open('bookings')),
      menu(tr('Chat Monitoring','مراقبة المحادثات'), Icons.forum_outlined, () => open('conversations')),
      menu(tr('My Account','حسابي'), Icons.person_outline, widget.onProfile),
    ]);
  }
}
