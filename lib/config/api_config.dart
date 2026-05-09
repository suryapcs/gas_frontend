class ApiConfig {
  // static const String baseUrl = 'http://localhost/Gas/gas_backend/api';       // Web browser only (local)
  // static const String baseUrl = 'http://10.0.2.2/Gas/gas_backend/api';        // Android emulator (local)
  // static const String baseUrl = 'http://192.168.1.14/Gas/gas_backend/api';    // Real device WiFi (local)
  static const String baseUrl =
      'https://pcstech.in/gasbooking_backend/api'; // ✅ Live Production Server

  // Auth
  static const String login = '$baseUrl/auth/login.php';
  static const String register = '$baseUrl/auth/register.php';
  static const String logout = '$baseUrl/auth/logout.php';

  // User
  static const String getProfile = '$baseUrl/user/get_profile.php';
  static const String updateProfile = '$baseUrl/user/update_profile.php';
  static const String getDashboard = '$baseUrl/user/get_dashboard.php';

  // Booking
  static const String checkEligibility =
      '$baseUrl/booking/check_eligibility.php';
  static const String createBooking = '$baseUrl/booking/create_booking.php';
  static const String getBookings = '$baseUrl/booking/get_bookings.php';
  static const String cancelBooking = '$baseUrl/booking/cancel_booking.php';

  // Tracking
  static const String getTracking = '$baseUrl/tracking/get_tracking.php';
  static const String updateLocation = '$baseUrl/tracking/update_location.php';

  // Admin
  static const String getAllUsers = '$baseUrl/admin/get_all_users.php';
  static const String createUser = '$baseUrl/admin/create_user.php';
  static const String updateUser = '$baseUrl/admin/update_user.php';
  static const String getAllBookings = '$baseUrl/admin/get_all_bookings.php';
  static const String updateBookingStatus =
      '$baseUrl/admin/update_booking_status.php';
  static const String getAnalytics = '$baseUrl/admin/get_analytics.php';
}
