import 'package:flutter/material.dart';
import '../services/api_service.dart';

const patientPrimary = Color(0xFF087E76);

String patientTr(BuildContext context, String en, String ar) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

class PatientPage extends StatelessWidget {
  final String title;
  final Widget child;

  const PatientPage({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 16 : 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class PatientNotice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const PatientNotice({super.key, required this.icon, required this.title,
    required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE8E5)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: patientPrimary),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(description, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}

class PatientLoadError extends StatelessWidget {
  final String message;
  final VoidCallback retry;
  const PatientLoadError({super.key, required this.message, required this.retry});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(message, textAlign: TextAlign.center),
    const SizedBox(height: 12),
    OutlinedButton(onPressed: retry, child: Text(patientTr(context, 'Try again', 'إعادة المحاولة'))),
  ]);
}

String bookingStatus(BuildContext context, String status) {
  switch (status) {
    case 'Pending': return patientTr(context, 'Pending confirmation', 'بانتظار التأكيد');
    case 'Confirmed': return patientTr(context, 'Confirmed', 'مؤكد');
    case 'Rejected': return patientTr(context, 'Rejected', 'مرفوض');
    case 'Cancelled': return patientTr(context, 'Cancelled', 'ملغى');
    case 'Completed': return patientTr(context, 'Completed', 'مكتمل');
    default: return status;
  }
}

String slotLabel(BuildContext context, String slot) {
  final hour = int.parse(slot.split(':').first);
  final local = MaterialLocalizations.of(context);
  final start = local.formatTimeOfDay(TimeOfDay(hour: hour, minute: 0));
  final end = local.formatTimeOfDay(TimeOfDay(hour: hour + 1, minute: 0));
  return '$start – $end';
}


String bookingBlockDate(BuildContext context, dynamic value) {
  final parsed = DateTime.tryParse(value?.toString() ?? '');
  if (parsed == null) return '';
  final jordan = parsed.toUtc().add(const Duration(hours: 3));
  final local = MaterialLocalizations.of(context);
  return '${local.formatFullDate(jordan)} • ${local.formatTimeOfDay(TimeOfDay(hour: jordan.hour, minute: jordan.minute))}';
}

int bookingWarningCount(Map<String, dynamic>? policy) =>
    int.tryParse(policy?['rejection_count']?.toString() ?? '') ?? 0;

bool bookingIsBlocked(Map<String, dynamic>? policy) =>
    policy?['blocked'] == true || policy?['blocked'] == 1 ||
    bookingWarningCount(policy) >= 5;

class BookingWarningCard extends StatelessWidget {
  final Map<String, dynamic> policy;
  const BookingWarningCard({super.key, required this.policy});
  @override
  Widget build(BuildContext context) {
    String tr(String en, String ar) => patientTr(context, en, ar);
    final blocked = bookingIsBlocked(policy);
    final count = bookingWarningCount(policy).clamp(0, 5).toInt();
    final until = bookingBlockDate(context, policy['blocked_until']);
    final color = blocked ? const Color(0xFFB91C1C) : count >= 3 ? const Color(0xFF9A3412) : const Color(0xFF8A5500);
    return Card(
      color: blocked ? const Color(0xFFFEE2E2) : count >= 3 ? const Color(0xFFFFEDD5) : const Color(0xFFFFF3D6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: color.withAlpha(100))),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(blocked ? Icons.block : Icons.warning_amber_rounded, color: color), const SizedBox(width: 8), Expanded(child: Text(blocked ? tr('Booking blocked — $count / 5', 'الحجز محظور — $count / 5') : tr('Booking warning $count / 5', 'إنذار حجز $count / 5'), style: TextStyle(color: color, fontWeight: FontWeight.bold)))]),
        const SizedBox(height: 8),
        Row(children: List.generate(5, (i) => Expanded(child: Container(
          height: 7, margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(color: i < count ? color : const Color(0xFFD1D5DB), borderRadius: BorderRadius.circular(4)),
        )))),
        const SizedBox(height: 8),
        Text(blocked ? (until.isEmpty ? tr('Booking is blocked. Contact the clinic for a review. Your medical reports remain available.', 'الحجز محظور. تواصل مع العيادة للمراجعة. تقاريرك الطبية تبقى متاحة.') : tr('Booking is unavailable until $until (Jordan time). Contact the clinic for a review. Your medical reports remain available.', 'الحجز غير متاح حتى $until (توقيت الأردن). تواصل مع العيادة للمراجعة. تقاريرك الطبية تبقى متاحة.')) : tr('${5-count} more rejected requests will trigger a one-year booking block. Contact the clinic if a rejection was not your fault.', 'تبقى ${5-count} حالات رفض قبل حظر الحجز لمدة سنة. تواصل مع العيادة إذا لم يكن الرفض بسببك.')),
      ])),
    );
  }
}

/// Fetch the phone only when requested; the backend checks the live booking.
class BookingContactButton extends StatelessWidget {
  final Map<String, dynamic> booking;
  final String token;
  final bool viewerIsDoctor;

  const BookingContactButton({super.key, required this.booking,
    required this.token, required this.viewerIsDoctor});

  @override
  Widget build(BuildContext context) {
    if (booking['status'] != 'Confirmed') return const SizedBox.shrink();
    final id = int.tryParse(booking['booking_id']?.toString() ?? '');
    if (id == null) return const SizedBox.shrink();
    final label = viewerIsDoctor
        ? patientTr(context, 'Patient phone number', 'رقم هاتف المريض')
        : patientTr(context, 'Doctor phone number', 'رقم هاتف الطبيب');
    return OutlinedButton.icon(
      icon: const Icon(Icons.phone_outlined),
      label: Text(label),
      onPressed: () {
        final contact = ApiService.request('GET', '/booking-contact/$id', token: token);
        showDialog<void>(context: context, builder: (dialogContext) {
          String tr(String en, String ar) => patientTr(dialogContext, en, ar);
          return AlertDialog(
            title: Text(label),
            content: FutureBuilder<Map<String, dynamic>>(
              future: contact,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const SizedBox(height: 56,
                    child: Center(child: CircularProgressIndicator()));
                }
                if (snapshot.hasError) {
                  return Text(tr('Phone number unavailable. Refresh your bookings and try again.',
                    'رقم الهاتف غير متاح. حدّث حجوزاتك وحاول مجدداً.'));
                }
                final phone = snapshot.data?['phone_number']?.toString().trim() ?? '';
                if (phone.isEmpty) {
                  return Text(tr('No phone number registered.', 'لا يوجد رقم هاتف مسجل.'));
                }
                return SelectableText(phone, textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold));
              },
            ),
            actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(tr('Close', 'إغلاق')))],
          );
        });
      },
    );
  }
}
