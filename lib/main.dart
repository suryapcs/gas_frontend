import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'models/user_model.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/user_dashboard.dart';
import 'screens/user/book_gas_screen.dart';
import 'screens/user/my_bookings_screen.dart';
import 'screens/user/tracking_screen.dart';
import 'screens/user/profile_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/manage_users_screen.dart';
import 'screens/admin/create_user_screen.dart';
import 'screens/admin/manage_bookings_screen.dart';
import 'screens/admin/booking_detail_screen.dart';
import 'screens/admin/analytics_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(create: (_) => AppState(), child: const GasBookApp()),
  );
}

class AppState extends ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;

  void setUser(UserModel u) {
    _user = u;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }
}

class GasBookApp extends StatelessWidget {
  const GasBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GasBook',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      initialRoute: '/splash',
      routes: {
        '/splash':              (_) => const SplashScreen(),
        '/login':               (_) => const LoginScreen(),
        '/register':            (_) => const RegisterScreen(),
        '/user/dashboard':      (_) => const UserDashboard(),
        '/user/book':           (_) => const BookGasScreen(),
        '/user/bookings':       (_) => const MyBookingsScreen(),
        '/user/profile':        (_) => const ProfileScreen(),
        '/admin/dashboard':     (_) => const AdminDashboard(),
        '/admin/users':         (_) => const ManageUsersScreen(),
        '/admin/users/create':  (_) => const CreateUserScreen(),
        '/admin/bookings':      (_) => const ManageBookingsScreen(),
        '/admin/analytics':     (_) => const AnalyticsScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/user/tracking') {
          return MaterialPageRoute(
            builder: (_) => TrackingScreen(booking: settings.arguments as Map),
          );
        }
        if (settings.name == '/admin/bookings/detail') {
          return MaterialPageRoute(
            builder: (_) => BookingDetailScreen(booking: settings.arguments as Map),
          );
        }
        return null;
      },
    );
  }

  ThemeData _buildTheme() {
    const primary   = Color(0xFFFF6B35);
    const secondary = Color(0xFF1A1A2E);
    const surface   = Color(0xFF16213E);
    const card      = Color(0xFF0F3460);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: secondary,
      colorScheme: const ColorScheme.dark(
        primary:   primary,
        secondary: Color(0xFFE94560),
        surface:   surface,
        onPrimary: Colors.white,
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: secondary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: const TextStyle(color: Colors.white60),
        hintStyle: const TextStyle(color: Colors.white38),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white10),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: secondary,
        selectedItemColor: primary,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
