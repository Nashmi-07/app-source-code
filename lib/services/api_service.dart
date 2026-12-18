import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

String normalizeDigits(String value) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  for (int i = 0; i < 10; i++) {
    value = value.replaceAll(arabic[i], '$i');
  }
  return value.trim();
}

// MySQL stores experience as a non-negative signed INT (years).
int? parseExperience(String value) {
  final normalized = normalizeDigits(value);
  if (!RegExp(r'^[0-9]{1,10}$').hasMatch(normalized)) return null;
  final years = int.tryParse(normalized);
  return years != null && years <= 2147483647 ? years : null;
}

class ApiException implements Exception {
  final int statusCode;
  final String? detail;
  ApiException(this.statusCode, [this.detail]);
}

String apiError(Object error, bool ar) {
  String tr(String en, String arabic) => ar ? arabic : en;
  if (error is ApiException) {
    switch (error.statusCode) {
      case 429: return tr('Too many attempts. Try again in 15 minutes.', 'محاولات كثيرة. حاول مرة أخرى بعد 15 دقيقة.');
      case 401: return tr('Invalid login or expired session', 'معلومات الدخول غير صحيحة أو انتهت الجلسة');
      case 409: return tr('National ID already registered', 'الرقم الوطني مسجل مسبقاً');
      case 422: return tr('Please check your information', 'يرجى التأكد من المعلومات المدخلة');
    }
  }
  return tr('Connection failed. Please try again.', 'تعذر الاتصال، يرجى المحاولة مرة أخرى.');
}

class AccountSession {
  final String token;
  final String role;
  final String nationalId;
  final bool profileCompleted;
  const AccountSession({required this.token, required this.role, required this.nationalId, required this.profileCompleted});
}

class ApiService {
  static const baseUrl = String.fromEnvironment('API_URL', defaultValue: 'https://physiotherapy-api.onrender.com');
  static const sessionStorage = FlutterSecureStorage();

  static Future<Map<String, dynamic>> request(String method, String endpoint, {Map<String, dynamic>? data, String? token}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = <String, String>{'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'};
    final body = data == null ? null : jsonEncode(data);
    final future = switch (method) {
      'GET' => http.get(url, headers: headers),
      'POST' => http.post(url, headers: headers, body: body),
      'PATCH' => http.patch(url, headers: headers, body: body),
      _ => throw ArgumentError('Unsupported method'),
    };
    final response = await future.timeout(const Duration(seconds: 90));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String? detail;
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map && decoded['detail'] is String) detail = decoded['detail'] as String;
      } catch (_) {}
      throw ApiException(response.statusCode, detail);
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  static Future<AccountSession> _saveSession(Map<String, dynamic> result, String nationalId) async {
    final token = result['access_token'] as String;
    await sessionStorage.write(key: 'access_token', value: token);
    return AccountSession(token: token, role: result['role'] as String, nationalId: nationalId, profileCompleted: result['profile_completed'] == true);
  }

  static Future<AccountSession> register(String nationalId, String password) async {
    final result = await request('POST', '/auth/register', data: {'national_id': nationalId, 'password': password});
    return _saveSession(result, nationalId);
  }

  static Future<AccountSession> login(String nationalId, String password) async {
    final result = await request('POST', '/auth/login', data: {'national_id': nationalId, 'password': password});
    return _saveSession(result, nationalId);
  }

  static Future<Map<String, dynamic>> getProfile(String token) => request('GET', '/users/me', token: token);

  static Future<void> updateProfile(String token, String phoneNumber, {String? firstName, String? lastName, String? dateOfBirth, String? gender, String? medicalStatus}) async {
    await request('PATCH', '/users/me', token: token, data: {
      'phone_number': phoneNumber,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (gender != null) 'gender': gender,
      if (medicalStatus != null) 'medical_status': medicalStatus,
    });
  }

  static Future<AccountSession?> restoreSession() async {
    final token = await sessionStorage.read(key: 'access_token');
    if (token == null) return null;
    try {
      final profile = await getProfile(token);
      return AccountSession(token: token, role: profile['role'] as String, nationalId: profile['national_id'] as String, profileCompleted: profile['profile_completed'] == true);
    } on ApiException catch (error) {
      if (error.statusCode != 401) rethrow;
      await sessionStorage.delete(key: 'access_token');
      return null;
    }
  }

  static Future<void> logout(String token) async {
    try {
      await request('POST', '/auth/logout', token: token);
    } on ApiException catch (error) {
      if (error.statusCode != 401) rethrow;
    }
    await sessionStorage.delete(key: 'access_token');
  }
}
