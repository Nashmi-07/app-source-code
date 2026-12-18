import 'package:flutter/material.dart';
import '../services/patient_api.dart';
import 'patient_page_ui.dart';
import 'book_appointment_page.dart';

class MyBookingsPage extends StatefulWidget {
  final PatientApi api;
  const MyBookingsPage({super.key, required this.api});
  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  String selected = 'upcoming';
  bool loading = true;
  Object? error;
  List<Map<String, dynamic>> bookings = [];
  Map<String, dynamic>? policy;
  String tr(String en, String ar) => patientTr(context, en, ar);
  bool get ar => Localizations.localeOf(context).languageCode == 'ar';
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final rows = await widget.api.bookings();
      final status = await widget.api.bookingPolicy();
      if (mounted) setState(() { bookings = rows; policy = status; });
    } catch (e) { if (mounted) setState(() => error = e); }
    finally { if (mounted) setState(() => loading = false); }
  }
  Future<void> openBooking([Map<String, dynamic>? booking]) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => BookAppointmentPage(api: widget.api, booking: booking)));
    if (mounted) { if (changed == true) setState(() => selected = 'upcoming'); await load(); }
  }
  Future<void> cancel(int id) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(tr('Cancel appointment?', 'إلغاء الموعد؟')),
      content: Text(tr('This will release your reserved time.', 'سيصبح وقت الجلسة متاحاً للحجز مجدداً.')),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Keep', 'احتفاظ'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Cancel appointment', 'إلغاء الموعد')))]));
    if (!mounted || ok != true) return;
    setState(() => loading = true);
    try { await widget.api.cancel(id); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(patientError(e, ar)))); }
    if (mounted) await load();
  }
  Future<void> confirm(Map<String,dynamic> b) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(tr('Confirm appointment?', 'تأكيد الموعد؟')),
      content: Text(tr('Confirm that you can attend at the selected time.', 'أكد أنك متاح في الموعد المحدد.')),
      actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: Text(tr('Back','رجوع'))), FilledButton(onPressed: () => Navigator.pop(c,true), child: Text(tr('Confirm','تأكيد')))],
    ));
    if (!mounted || ok != true) return;
    setState(() => loading = true);
    try { await widget.api.confirm(b); }
    catch(e) { if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(patientError(e,ar)))); }
    if (mounted) await load();
  }
  @override
  Widget build(BuildContext context) {
    final rows = bookings.where((b) => (b['upcoming'] == true) == (selected == 'upcoming')).toList();
    if (selected == 'history') rows.sort((a,b) => '${b['booking_date']} ${b['booking_time']}'.compareTo('${a['booking_date']} ${a['booking_time']}'));
    return PatientPage(title: tr('My Bookings', 'حجوزاتي'), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (policy != null && (bookingIsBlocked(policy) || bookingWarningCount(policy) > 0)) BookingWarningCard(policy: policy!),
      Wrap(spacing: 10, runSpacing: 8, alignment: WrapAlignment.center, children: [
        ChoiceChip(label: Text(tr('Upcoming', 'القادمة')), selected: selected == 'upcoming', onSelected: (_) => setState(() => selected = 'upcoming')),
        ChoiceChip(label: Text(tr('History', 'السابقة')), selected: selected == 'history', onSelected: (_) => setState(() => selected = 'history')),
        IconButton(onPressed: loading ? null : load, tooltip: tr('Refresh', 'تحديث'), icon: const Icon(Icons.refresh)),
      ]),
      const SizedBox(height: 20),
      if (loading) const Center(child: CircularProgressIndicator())
      else if (error != null) PatientLoadError(message: patientError(error!, ar), retry: load)
      else if (rows.isEmpty) PatientNotice(icon: Icons.calendar_today_outlined, title: tr('No appointments', 'لا توجد مواعيد'), description: tr('Your bookings will appear here.', 'ستظهر حجوزاتك هنا.'))
      else ...rows.map((b) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(b['doctor_name']?.toString() ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('${b['booking_date']} • ${slotLabel(context, b['booking_time'] as String)}'),
        Text(b['status']=='Pending' && b['confirmation_requested']==true ? tr('Doctor requested confirmation', 'الطبيب طلب تأكيد الموعد') : bookingStatus(context, b['status'] as String), style: const TextStyle(color: patientPrimary, fontWeight: FontWeight.bold)),
        if (b['warning_number'] != null) Text(tr('Warning recorded: ${b['warning_number']} / 5', 'تم تسجيل إنذار: ${b['warning_number']} / 5'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 8), Text(b['visit_address']?.toString() ?? ''),
        if (b['status'] == 'Confirmed') BookingContactButton(booking: b, token: widget.api.token, viewerIsDoctor: false),
        if (b['upcoming'] == true || b['can_cancel'] == true) ...[const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (b['upcoming']==true && b['status']=='Pending' && b['confirmation_requested']==true) FilledButton(onPressed: () => confirm(b), child: Text(tr('Confirm appointment','تأكيد الموعد'))),
            if (b['upcoming']==true && policy != null && error == null && !loading && !bookingIsBlocked(policy)) OutlinedButton(onPressed: () => openBooking(b), child: Text(tr('Reschedule', 'تعديل الموعد'))),
            if (b['can_cancel']==true || b['upcoming']==true) TextButton(onPressed: () => cancel(b['booking_id'] as int), child: Text(tr('Cancel', 'إلغاء'))),
          ]),
        ],
      ])))) ,
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: loading || policy == null || error != null || bookingIsBlocked(policy) || bookings.any((b) => b['status']=='Pending' || b['status']=='Confirmed') ? null : () => openBooking(), icon: const Icon(Icons.add), label: Text(tr('Book a new appointment', 'حجز موعد جديد'))),
    ]));
  }
}
