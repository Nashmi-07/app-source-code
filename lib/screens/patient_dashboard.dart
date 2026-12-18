import 'dart:async';
import 'package:flutter/material.dart';
import '../services/patient_api.dart';
import 'patient_page_ui.dart';
import 'book_appointment_page.dart';
import 'my_bookings_page.dart';
import 'medical_reports_page.dart';
import 'messages_page.dart';

class PatientDashboard extends StatefulWidget {
  final String firstName;
  final String token;
  final VoidCallback? onProfile;

  const PatientDashboard({super.key, required this.firstName, required this.onProfile, required this.token});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  PatientApi get api => PatientApi(widget.token);
  late Future<List<Map<String, dynamic>>> bookings;

  Map<String, dynamic>? policy;
  Timer? policyTimer;
  bool fetchingPolicy = false;
  bool policyError = false;

  @override
  void initState() {
    super.initState();
    bookings = api.bookings();
    loadPolicy();
    policyTimer = Timer.periodic(const Duration(seconds: 20), (_) => loadPolicy());
  }
  @override
  void dispose() { policyTimer?.cancel(); super.dispose(); }
  Future<void> loadPolicy() async {
    if (fetchingPolicy) return;
    fetchingPolicy = true;
    try {
      final result = await api.bookingPolicy();
      if (mounted) setState(() { policy = result; policyError = false; });
    } catch (_) {
      if (mounted) setState(() => policyError = true);
    } finally { fetchingPolicy = false; }
  }
  void refresh() { setState(() => bookings = api.bookings()); loadPolicy(); }

  @override
  Widget build(BuildContext context) {
    String tr(String en, String ar) => patientTr(context, en, ar);

    Future<void> openPage(Widget page) async {
      final changed = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
      if (!mounted) return;
      refresh();
      if (changed == true) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr("Appointment saved", "تم حفظ الموعد"))));
    }

    Widget dashboardButton(String label, IconData icon, VoidCallback? action) {
      return OutlinedButton(
        onPressed: action,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: patientPrimary,
          minimumSize: const Size(0, 110),
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: const BorderSide(color: Color(0xFFDCE8E5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32),
            const SizedBox(height: 12),
            Text(label, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('Welcome, ${widget.firstName}!', 'أهلاً بك، ${widget.firstName}!'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(tr('How can we help you today?', 'كيف يمكننا مساعدتك اليوم؟'),
          style: const TextStyle(fontSize: 16, color: Colors.black54)),
        const SizedBox(height: 25),
        if (policy != null && (bookingIsBlocked(policy) || bookingWarningCount(policy) > 0)) ...[
          BookingWarningCard(policy: policy!),
          const SizedBox(height: 16),
        ],
        if (policyError) ...[
          Text(tr('Could not refresh booking restrictions.', 'تعذر تحديث قيود الحجز.')),
          TextButton(onPressed: loadPolicy, child: Text(tr('Retry', 'إعادة المحاولة'))),
        ],
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: patientPrimary,
            borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.calendar_month_outlined, size: 36, color: Colors.white),
            const SizedBox(height: 15),
            Text(tr('Your Next Appointment', 'موعدك القادم'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            FutureBuilder<List<Map<String, dynamic>>>(future: bookings, builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const CircularProgressIndicator(color: Colors.white);
              if (snap.hasError) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('Could not load appointments', 'تعذر تحميل المواعيد'), style: const TextStyle(color: Colors.white)),
                TextButton(onPressed: refresh, style: TextButton.styleFrom(foregroundColor: Colors.white), child: Text(tr('Retry', 'إعادة المحاولة'))),
              ]);
              final upcoming = (snap.data ?? []).where((b) => b['upcoming'] == true).toList();
              if (upcoming.isEmpty) return Text(tr('No upcoming appointments', 'لا توجد مواعيد قادمة'), style: const TextStyle(color: Colors.white));
              final b = upcoming.first;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b['doctor_name']?.toString() ?? '', style: const TextStyle(color: Colors.white, fontSize: 18)),
                Text('${b['booking_date']} • ${slotLabel(context, b['booking_time'] as String)}', style: const TextStyle(color: Colors.white)),
                Text(bookingStatus(context, b['status'] as String), style: const TextStyle(color: Colors.white)),
              ]);
            }),
          ]),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: policy == null || policyError || bookingIsBlocked(policy) ? null : () => openPage(BookAppointmentPage(api: api)),
          icon: const Icon(Icons.calendar_month),
          label: Text(tr('Book an Appointment', 'حجز موعد جديد'), style: const TextStyle(fontSize: 17)),
          style: FilledButton.styleFrom(backgroundColor: patientPrimary, minimumSize: const Size(0, 60)),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth < 290 || MediaQuery.textScalerOf(context).scale(16) > 22 ? 1 : 2;
          final buttonWidth = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(width: buttonWidth, child: dashboardButton(tr('My Bookings', 'حجوزاتي'),
              Icons.calendar_today_outlined, () => openPage(MyBookingsPage(api: api)))),
            SizedBox(width: buttonWidth, child: dashboardButton(tr('Medical Reports', 'التقارير الطبية'),
              Icons.description_outlined, () => openPage(MedicalReportsPage(api: api)))),
            SizedBox(width: buttonWidth, child: dashboardButton(tr('Messages', 'المحادثات'),
              Icons.chat_bubble_outline, () => openPage(MessagesPage(api: api)))),
            SizedBox(width: buttonWidth, child: dashboardButton(tr('My Account', 'حسابي'),
              Icons.person_outline, widget.onProfile)),
          ]);
        }),
        const SizedBox(height: 15),
      ],
    );
  }
}
