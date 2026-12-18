import 'api_service.dart';

class DoctorApi {
  final String token;
  const DoctorApi(this.token);
  Future<Map<String,dynamic>> request(String method, String path, {Map<String,dynamic>? data}) =>
    ApiService.request(method, '/doctor$path', token: token, data: data);
  Future<List<Map<String,dynamic>>> list(String path, String key) async {
    final result = await request('GET', path);
    return (result[key] as List).map((e) => Map<String,dynamic>.from(e as Map)).toList();
  }
  Future<List<Map<String,dynamic>>> bookings() => list('/bookings', 'bookings');
  Future<List<Map<String,dynamic>>> reports() => list('/reports', 'reports');
  Future<void> action(Map<String,dynamic> b, String action) async {
    await request('POST', '/bookings/${b['booking_id']}/$action', data: {
      'booking_date': b['booking_date'], 'booking_time': b['booking_time'], 'visit_address': b['visit_address'],
    });
  }
  Future<void> report(int id, String diagnosis, String treatment, String recommendations) async {
    await request('POST', '/bookings/$id/reports', data: {'diagnosis': diagnosis, 'treatment': treatment, 'recommendations': recommendations});
  }
  Future<Map<String,dynamic>> messages(int id) => request('GET', '/bookings/$id/messages');
  Future<void> send(int id, String message) async { await request('POST', '/bookings/$id/messages', data: {'message': message}); }
}

String doctorError(Object error, bool ar) {
  if (error is ApiException) {
    switch (error.statusCode) {
      case 403: return ar ? 'هذه الخدمة غير متاحة لحسابك أو لهذا الموعد.' : 'This service is not available for your account or appointment.';
      case 404: return ar ? 'العنصر غير موجود.' : 'Item not found.';
      case 409: return ar ? 'تغيرت حالة الموعد. حدّث البيانات وحاول مجدداً.' : 'Appointment status changed. Refresh and try again.';
      case 422: return ar ? 'تحقق من المعلومات المدخلة.' : 'Please check your information.';
    }
  }
  return apiError(error, ar);
}
