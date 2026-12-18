import 'api_service.dart';

class PatientApi {
  final String token;
  const PatientApi(this.token);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? data,
  }) => ApiService.request(method, '/patient$path', token: token, data: data);

  Future<List<Map<String, dynamic>>> _list(String path, String key) async {
    final result = await _request('GET', path);
    return (result[key] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<Map<String, dynamic>> bookingPolicy() => _request('GET', '/booking-policy');
  Future<List<Map<String, dynamic>>> doctors() => _list('/doctors', 'doctors');
  Future<List<Map<String, dynamic>>> bookings() =>
      _list('/bookings', 'bookings');
  Future<List<Map<String, dynamic>>> reports() => _list('/reports', 'reports');

  Future<List<String>> availability(
    int doctor,
    String date, {
    int? exclude,
  }) async {
    final query = Uri(
      queryParameters: {
        'doctor_id': '$doctor',
        'booking_date': date,
        if (exclude != null) 'exclude_booking_id': '$exclude',
      },
    ).query;
    final result = await _request('GET', '/availability?$query');
    return List<String>.from(result['slots'] as List);
  }

  Future<void> saveBooking(
    int doctor,
    String date,
    String time,
    String address, {
    int? id,
  }) async {
    await _request(
      id == null ? 'POST' : 'PATCH',
      id == null ? '/bookings' : '/bookings/$id',
      data: {
        'doctor_id': doctor,
        'booking_date': date,
        'booking_time': time,
        'visit_address': address,
      },
    );
  }

  Future<void> confirm(Map<String, dynamic> booking) async {
    await _request(
      'POST',
      '/bookings/${booking['booking_id']}/confirm',
      data: {
        'doctor_id': booking['doctor_id'],
        'booking_date': booking['booking_date'],
        'booking_time': booking['booking_time'],
        'visit_address': booking['visit_address'],
      },
    );
  }

  Future<void> cancel(int id) async =>
      _request('POST', '/bookings/$id/cancel').then((_) {});
  Future<Map<String, dynamic>> messages(int id) =>
      _request('GET', '/bookings/$id/messages');
  Future<void> send(int id, String message) async => _request(
    'POST',
    '/bookings/$id/messages',
    data: {'message': message},
  ).then((_) {});
}

String patientError(Object e, bool ar) {
  if (e is ApiException) {
    switch (e.statusCode) {
      case 409:
        if (e.detail == 'Maximum of 3 active bookings allowed') {
          return ar ? 'وصلت للحد الأقصى: ٣ حجوزات فعّالة. ألغِ أحد الحجوزات أو انتظر اكتماله.' : 'You have reached the limit of 3 active bookings. Cancel or complete one before booking again.';
        }
        return ar
            ? 'الموعد لم يعد متاحاً أو لا يمكن تعديله. حدّث البيانات.'
            : 'Slot unavailable or booking cannot be changed. Refresh and try again.';
      case 422:
        return ar
            ? 'تحقق من البيانات. يجب أن يكون الموعد بعد 12 ساعة على الأقل.'
            : 'Check your information. Appointments must be at least 12 hours ahead.';
      case 403:
        if (e.detail == 'Booking access blocked') {
          return ar ? 'الحجز محظور مؤقتاً. راجع تحذيرات الحجز أو تواصل مع العيادة.' : 'Booking is temporarily blocked. Check your booking warnings or contact the clinic.';
        }
        return ar
            ? 'الخدمة غير متاحة لهذا الحساب أو الحجز.'
            : 'This service is not available for this account or booking.';
      case 404:
        return ar ? 'العنصر غير موجود.' : 'Item not found.';
    }
  }
  return apiError(e, ar);
}
