import 'package:flutter/material.dart';
import '../services/doctor_api.dart';
import 'patient_page_ui.dart';
import 'doctor_pages.dart';

class DoctorDashboard extends StatefulWidget {
  final String fullName, token;
  final VoidCallback? onProfile;
  const DoctorDashboard({super.key, required this.fullName, required this.token, required this.onProfile});
  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}
class _DoctorDashboardState extends State<DoctorDashboard> {
  DoctorApi get api => DoctorApi(widget.token);
  late Future<List<Map<String,dynamic>>> bookings;
  @override
  void initState() { super.initState(); bookings = api.bookings(); }
  void refresh() => setState(() => bookings = api.bookings());
  Future<void> open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) refresh();
  }
  @override
  Widget build(BuildContext context) {
    String tr(String en,String ar) => patientTr(context,en,ar);
    Widget tile(String label, IconData icon, VoidCallback? onTap) => OutlinedButton.icon(
      onPressed: onTap, icon: Icon(icon, size: 26), label: Text(label, textAlign: TextAlign.center),
      style: OutlinedButton.styleFrom(backgroundColor: Colors.white, minimumSize: const Size(0,70), padding: const EdgeInsets.all(14), foregroundColor: patientPrimary));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('Welcome, ${widget.fullName}!', 'أهلاً بك، ${widget.fullName}!'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text(tr('Manage your home visits', 'إدارة جلسات العلاج المنزلي')),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: patientPrimary,borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.calendar_month_outlined,color: Colors.white,size: 34), const SizedBox(height: 12),
        Text(tr('Next appointment','الموعد القادم'),style: const TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold)), const SizedBox(height: 10),
        FutureBuilder<List<Map<String,dynamic>>>(future: bookings,builder: (context,snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child:CircularProgressIndicator(color: Colors.white));
          if (snap.hasError) return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('Could not load appointments','تعذر تحميل المواعيد'),style:const TextStyle(color:Colors.white)),TextButton(onPressed:refresh,child:Text(tr('Try again','إعادة المحاولة'),style:const TextStyle(color:Colors.white)))]);
          final rows = (snap.data ?? []).where((b)=>b['upcoming']==true).toList();
          if(rows.isEmpty) return Text(tr('No upcoming appointments','لا توجد مواعيد قادمة'),style:const TextStyle(color:Colors.white));
          final b=rows.first;
          return Text('${b['patient_name']}\n${b['booking_date']} • ${slotLabel(context,b['booking_time'] as String)}\n${bookingStatus(context,b['status'] as String)}',style:const TextStyle(color:Colors.white,fontSize:16));
        }),
      ])),
      const SizedBox(height:18),
      tile(tr('My Schedule','جدول مواعيدي'),Icons.calendar_today_outlined,()=>open(DoctorListPage(api:api,mode:'schedule'))), const SizedBox(height:12),
      tile(tr('My Patients','مرضاي'),Icons.people_outline,()=>open(DoctorListPage(api:api,mode:'patients'))), const SizedBox(height:12),
      tile(tr('Medical Reports','التقارير الطبية'),Icons.description_outlined,()=>open(DoctorListPage(api:api,mode:'reports'))), const SizedBox(height:12),
      tile(tr('Messages','المحادثات'),Icons.chat_bubble_outline,()=>open(DoctorListPage(api:api,mode:'messages'))), const SizedBox(height:12),
      tile(tr('My Account','حسابي'),Icons.person_outline,widget.onProfile),
    ]);
  }
}
