import 'api_service.dart';

class AdminApi {
  final String token;
  const AdminApi(this.token);

  Future<Map<String, dynamic>> request(String method, String path,
      {Map<String, dynamic>? data}) => ApiService.request(
        method, '/admin$path', token: token, data: data);

  Future<List<Map<String, dynamic>>> list(String key) async {
    final result = await request('GET', '/$key');
    return rows(result[key]);
  }

  static List<Map<String, dynamic>> rows(dynamic value) =>
      (value as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

String adminError(Object error, bool ar) {
  if (error is ApiException) {
    switch (error.statusCode) {
      case 403: return ar ? 'غير مصرح لهذه الخدمة' : 'Admin access required';
      case 404: return ar ? 'العنصر غير موجود' : 'Item not found';
      case 409: return ar ? 'الرقم الوطني مسجل مسبقاً' : 'National ID already registered';
    }
  }
  return apiError(error, ar);
}
