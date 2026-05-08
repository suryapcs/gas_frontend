import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AdminService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    return {'Content-Type': 'application/json', 'X-Auth-Token': token};
  }

  // Users
  static Future<Map<String, dynamic>> getAllUsers({String? search, String? role, int page = 1}) async {
    try {
      String url = '${ApiConfig.getAllUsers}?page=$page';
      if (search != null && search.isNotEmpty) url += '&search=$search';
      if (role != null && role.isNotEmpty) url += '&role=$role';
      final res = await http.get(Uri.parse(url), headers: await _headers());
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }

  static Future<Map<String, dynamic>> createUser(Map<String, dynamic> body) async {
    try {
      final res = await http.post(Uri.parse(ApiConfig.createUser), headers: await _headers(), body: jsonEncode(body));
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }

  static Future<Map<String, dynamic>> updateUser(Map<String, dynamic> body) async {
    try {
      final res = await http.post(Uri.parse(ApiConfig.updateUser), headers: await _headers(), body: jsonEncode(body));
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }

  // Bookings
  static Future<Map<String, dynamic>> getAllBookings({String? status, String? search, int page = 1}) async {
    try {
      String url = '${ApiConfig.getAllBookings}?page=$page';
      if (status != null && status.isNotEmpty) url += '&status=$status';
      if (search != null && search.isNotEmpty) url += '&search=$search';
      final res = await http.get(Uri.parse(url), headers: await _headers());
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }

  static Future<Map<String, dynamic>> updateBookingStatus(Map<String, dynamic> body) async {
    try {
      final res = await http.post(Uri.parse(ApiConfig.updateBookingStatus), headers: await _headers(), body: jsonEncode(body));
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }

  // Tracking
  static Future<Map<String, dynamic>> updateLocation({
    required int bookingId,
    required double lat,
    required double lng,
    String statusMessage = 'Agent is on the way',
  }) async {
    try {
      final res = await http.post(Uri.parse(ApiConfig.updateLocation), headers: await _headers(),
        body: jsonEncode({'booking_id': bookingId, 'lat': lat, 'lng': lng, 'status_message': statusMessage}));
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }

  // Analytics
  static Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final res = await http.get(Uri.parse(ApiConfig.getAnalytics), headers: await _headers());
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': '$e'};
    }
  }
}
