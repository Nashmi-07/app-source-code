import 'package:flutter/material.dart';

import '../services/patient_api.dart';
import 'patient_page_ui.dart';

class BookAppointmentPage extends StatefulWidget {
  final PatientApi api;
  final Map<String, dynamic>? booking;
  const BookAppointmentPage({super.key, required this.api, this.booking});

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  final addressController = TextEditingController();
  List<Map<String, dynamic>> doctors = [];
  List<String> slots = [];
  int? doctorId;
  DateTime? visitDate;
  String? slot;
  bool loading = true;
  bool saving = false;
  Object? error;
  Map<String, dynamic>? policy;
  bool get editing => widget.booking != null;
  int? get bookingId => widget.booking?['booking_id'] as int?;
  String tr(String en, String ar) => patientTr(context, en, ar);
  bool get ar => Localizations.localeOf(context).languageCode == 'ar';
  String dateText(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    if (b != null) {
      doctorId = b['doctor_id'] as int;
      visitDate = DateTime.tryParse(b['booking_date'] as String);
      addressController.text = b['visit_address'] as String;
    }
    loadDoctors();
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  Future<void> loadDoctors() async {
    setState(() {
      loading = true;
      error = null;
      policy = null;
      slots = [];
      slot = null;
    });
    try {
      final status = await widget.api.bookingPolicy();
      if (!mounted) return;
      setState(() => policy = status);
      if (bookingIsBlocked(status)) {
        setState(() => loading = false);
        return;
      }
      final result = await widget.api.doctors();
      if (!mounted) return;
      setState(() {
        doctors = result;
        loading = false;
      });
      if (doctorId != null && visitDate != null) await loadSlots();
    } catch (e) {
      if (mounted)
        setState(() {
          error = e;
          loading = false;
        });
    }
  }

  Future<void> loadSlots() async {
    if (doctorId == null || visitDate == null) return;
    setState(() {
      loading = true;
      error = null;
      slots = [];
      slot = null;
    });
    try {
      final result = await widget.api.availability(
        doctorId!,
        dateText(visitDate!),
        exclude: bookingId,
      );
      if (mounted)
        setState(() {
          slots = result;
          loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          error = e;
          loading = false;
        });
    }
  }

  Future<void> selectDate() async {
    // UI is only a convenience; the API enforces the Jordan-time 12-hour rule.
    final utcJordan = DateTime.now().toUtc().add(const Duration(hours: 3));
    final today = DateTime(utcJordan.year, utcJordan.month, utcJordan.day);
    final first = today;
    final last = DateTime(today.year, today.month, today.day + 365);
    final current = visitDate;
    final picked = await showDatePicker(
      context: context,
      initialDate:
          current != null && !current.isBefore(first) && !current.isAfter(last)
          ? current
          : first,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null || !mounted) return;
    setState(() {
      visitDate = picked;
      slot = null;
      slots = [];
    });
    await loadSlots();
  }

  Future<void> submit() async {
    if (policy == null || bookingIsBlocked(policy) || saving ||
        loading ||
        doctorId == null ||
        visitDate == null ||
        slot == null ||
        addressController.text.trim().isEmpty)
      return;
    setState(() => saving = true);
    try {
      await widget.api.saveBooking(
        doctorId!,
        dateText(visitDate!),
        slot!,
        addressController.text.trim(),
        id: bookingId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(patientError(e, ar))));
      await loadDoctors();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (bookingIsBlocked(policy)) {
      return PatientPage(title: tr('Booking blocked', 'الحجز محظور'), child: Column(children: [
        BookingWarningCard(policy: policy!),
        TextButton(onPressed: loadDoctors, child: Text(tr('Refresh', 'تحديث'))),
      ]));
    }
    final busy = loading || saving || policy == null;
    return PatientPage(
      title: editing
          ? tr('Reschedule appointment', 'تعديل الموعد')
          : tr('Book an Appointment', 'حجز موعد جديد'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            size: 72,
            color: patientPrimary,
          ),
          const SizedBox(height: 16),
          Text(
            tr('Home physiotherapy visit', 'زيارة علاج طبيعي منزلية'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'One-hour sessions. Book at least 12 hours ahead (Jordan time).',
              'مدة الجلسة ساعة. الحجز قبل الموعد بـ12 ساعة على الأقل (بتوقيت الأردن).',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (error != null)
            PatientLoadError(
              message: patientError(error!, ar),
              retry: loadDoctors,
            ),
          if (!loading && doctors.isEmpty && error == null)
            Text(
              tr(
                'No doctors are available yet.',
                'لا يوجد أطباء مضافون حالياً.',
              ),
            ),
          DropdownButtonFormField<int>(
            key: ValueKey(doctorId),
            initialValue: doctors.any((d) => d['doctor_id'] == doctorId)
                ? doctorId
                : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: tr('Doctor *', 'الطبيب *'),
              prefixIcon: const Icon(Icons.medical_services_outlined),
            ),
            items: doctors
                .map(
                  (d) => DropdownMenuItem<int>(
                    value: d['doctor_id'] as int,
                    child: Text(
                      '${d['full_name'] ?? ''}${d['experience'] == null ? '' : ' — ${d['experience']} ${tr('years of experience', 'سنوات خبرة')}'}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: busy || editing
                ? null
                : (v) {
                    setState(() {
                      doctorId = v;
                      slot = null;
                      slots = [];
                    });
                    loadSlots();
                  },
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: busy || doctorId == null ? null : selectDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              visitDate == null
                  ? tr('Choose date *', 'اختر التاريخ *')
                  : MaterialLocalizations.of(context)
                        .formatFullDate(visitDate!),
              textAlign: TextAlign.center,
            ),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          ),
          const SizedBox(height: 18),
          Text(
            tr('Available sessions', 'الجلسات المتاحة'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (visitDate != null &&
              doctorId != null &&
              slots.isEmpty &&
              error == null)
            Text(
              tr(
                'No available sessions on this date.',
                'لا توجد جلسات متاحة في هذا التاريخ.',
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slots
                .map(
                  (s) => ChoiceChip(
                    label: Text(slotLabel(context, s)),
                    selected: slot == s,
                    onSelected: busy ? null : (_) => setState(() => slot = s),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: addressController,
            enabled: !busy,
            maxLength: 255,
            minLines: 2,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.streetAddress,
            decoration: InputDecoration(
              labelText: tr('Visit address *', 'عنوان الزيارة *'),
              hintText: tr(
                'Area, street, building, floor',
                'المنطقة، الشارع، المبنى، الطابق',
              ),
              prefixIcon: const Icon(Icons.location_on_outlined),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed:
                busy || slot == null || addressController.text.trim().isEmpty
                ? null
                : submit,
            icon: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(
              editing
                  ? tr('Save new appointment', 'حفظ الموعد الجديد')
                  : tr('Request appointment', 'طلب حجز موعد'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Requests remain pending until confirmed.',
              'يبقى الطلب بانتظار التأكيد.',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
