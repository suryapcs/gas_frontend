import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/booking_model.dart';

class BookingService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'X-Auth-Token': token,
    };
  }

  static Future<Map<String, dynamic>> checkEligibility() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.checkEligibility),
        headers: await _headers(),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> createBooking(Map<String, dynamic> body) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.createBooking),
        headers: await _headers(),
        body: jsonEncode(body),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<List<BookingModel>> getBookings({String? status, int page = 1}) async {
    try {
      String url = '${ApiConfig.getBookings}?page=$page';
      if (status != null) url += '&status=$status';
      final res = await http.get(Uri.parse(url), headers: await _headers());
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        return (data['data']['bookings'] as List)
            .map((b) => BookingModel.fromJson(b))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> cancelBooking(int bookingDbId) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.cancelBooking),
        headers: await _headers(),
        body: jsonEncode({'booking_id': bookingDbId}),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getTracking(int bookingDbId) async {
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.getTracking}?booking_id=$bookingDbId'),
        headers: await _headers(),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.getDashboard),
        headers: await _headers(),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {'success': false, 'message': 'Connection failed: $e'};
    }
  }
}
