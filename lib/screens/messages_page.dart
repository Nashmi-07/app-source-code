import 'package:flutter/material.dart';
import '../services/patient_api.dart';
import 'patient_page_ui.dart';
import 'conversation_page.dart';

class MessagesPage extends StatefulWidget {
  final PatientApi api;
  const MessagesPage({super.key, required this.api});
  @override
  State<MessagesPage> createState() => _MessagesPageState();
}
class _MessagesPageState extends State<MessagesPage> {
  late Future<List<Map<String, dynamic>>> bookings;
  String tr(String en, String ar) => patientTr(context, en, ar);
  @override
  void initState() { super.initState(); bookings = widget.api.bookings(); }
  void refresh() => setState(() => bookings = widget.api.bookings());
  @override
  Widget build(BuildContext context) => PatientPage(title: tr('Messages', 'المحادثات'), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    PatientNotice(icon: Icons.chat_bubble_outline, title: tr('Talk to your physiotherapist', 'تواصل مع طبيب العلاج الطبيعي'),
      description: tr('Chat opens after confirmation. Authorized clinic staff may review messages. Not an emergency service.', 'تفتح المحادثة بعد تأكيد الحجز. قد يراجع الموظفون المخولون الرسائل. ليست خدمة للطوارئ.')),
    const SizedBox(height: 16),
    OutlinedButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh), label: Text(tr('Refresh', 'تحديث'))),
    FutureBuilder<List<Map<String, dynamic>>>(future: bookings, builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (snap.hasError) return PatientLoadError(message: patientError(snap.error!, Localizations.localeOf(context).languageCode == 'ar'), retry: refresh);
      final rows = (snap.data ?? []).where((b) => ['Confirmed','Completed'].contains(b['status'])).toList();
      if (rows.isEmpty) return Padding(padding: const EdgeInsets.all(16), child: Text(tr('No eligible conversations yet.', 'لا توجد محادثات متاحة بعد.')));
      return Column(children: rows.map((b) => Card(child: ListTile(
        leading: const Icon(Icons.chat_bubble_outline, color: patientPrimary), title: Text(b['doctor_name']?.toString() ?? ''),
        subtitle: Text('${b['booking_date']} • ${bookingStatus(context, b['status'] as String)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookingChatPage(api: widget.api, booking: b))),
      ))).toList());
    }),
  ]));
}

class BookingChatPage extends StatelessWidget {
  final PatientApi api;
  final Map<String, dynamic> booking;
  const BookingChatPage({super.key, required this.api, required this.booking});

  @override
  Widget build(BuildContext context) {
    final id = booking['booking_id'] as int;
    return ConversationPage(
      title: booking['doctor_name']?.toString() ?? patientTr(context, 'Doctor', 'الطبيب'),
      booking: booking,
      viewer: 'Patient',
      fetchMessages: () => api.messages(id),
      sendMessage: (text) => api.send(id, text),
      errorMessage: patientError,
    );
  }
}
