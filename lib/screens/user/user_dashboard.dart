import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/status_badge.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _currentIndex = 0;
  Map<String, dynamic>? _dashData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);
    final res = await BookingService.getDashboard();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res['success'] == true) _dashData = res['data'];
    });
  }

  Future<void> _logout() async {
    final nav = Navigator.of(context);
    final appState = context.read<AppState>();
    await AuthService.logout();
    appState.clearUser();
    nav.pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text('GasBook', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          Text('Hello, ${user?.name.split(' ').first ?? ''}!', style: const TextStyle(fontSize: 12, color: Colors.white60)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () {}),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() => _currentIndex = i);
          if (i == 1) Navigator.pushNamed(context, '/user/bookings');
          if (i == 2) Navigator.pushNamed(context, '/user/profile');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final data = _dashData;
    final canBook = data?['can_book'] ?? true;
    final daysLeft = data?['days_remaining'] ?? 0;
    final activeBooking = data?['active_booking'];
    final nextDate = data?['next_booking_date'] ?? '';

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      color: const Color(0xFFFF6B35),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Consumer info card
          _consumerCard(),
          const SizedBox(height: 20),

          // Book Now or Timer card
          if (canBook)
            _bookNowCard()
          else
            _countdownCard(daysLeft, nextDate),
          const SizedBox(height: 20),

          // Stats row
          Row(children: [
            _statCard('Total Bookings', '${data?['total_bookings'] ?? 0}', Icons.receipt_long_rounded),
            const SizedBox(width: 12),
            _statCard('Last Booking', data?['last_booking_date'] ?? 'None', Icons.calendar_today_rounded),
          ]),
          const SizedBox(height: 20),

          // Active booking
          if (activeBooking != null) ...[
            Text('Active Order', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 12),
            BookingCard(
              booking: activeBooking,
              onTap: () {
                if (activeBooking['status'] == 'out_for_delivery') {
                  Navigator.pushNamed(context, '/user/tracking', arguments: activeBooking);
                }
              },
              trailing: activeBooking['status'] == 'out_for_delivery'
                  ? ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/user/tracking', arguments: activeBooking),
                      icon: const Icon(Icons.map_rounded, size: 16),
                      label: const Text('Track Order'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFAB47BC),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    )
                  : null,
            ),
          ],

          // Quick actions
          const SizedBox(height: 8),
          Text('Quick Actions', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 12),
          Row(children: [
            _quickAction(Icons.history_rounded, 'My Orders', () => Navigator.pushNamed(context, '/user/bookings')),
            const SizedBox(width: 12),
            _quickAction(Icons.person_outline_rounded, 'Profile', () => Navigator.pushNamed(context, '/user/profile')),
            const SizedBox(width: 12),
            _quickAction(Icons.support_agent_rounded, 'Support', () {}),
          ]),
        ]),
      ),
    );
  }

  Widget _consumerCard() {
    final user = context.watch<AppState>().user;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFE94560)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFFFF6B35).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(user?.name ?? '', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 2),
          Text('Consumer: ${user?.consumerNumber ?? '-'}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          Text(user?.city ?? '', style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ])),
      ]),
    );
  }

  Widget _bookNowCard() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/user/book').then((_) => _loadDashboard()),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F3460),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF66BB6A).withOpacity(0.4)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF66BB6A).withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add_shopping_cart_rounded, color: Color(0xFF66BB6A), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Book Gas Cylinder', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            Text('You are eligible to book now!', style: const TextStyle(fontSize: 13, color: Color(0xFF66BB6A))),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 16),
        ]),
      ),
    );
  }

  Widget _countdownCard(int daysLeft, String nextDate) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F3460),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFA726).withOpacity(0.4)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFA726).withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            Text('$daysLeft', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFFFFA726))),
            Text('days', style: const TextStyle(fontSize: 11, color: Color(0xFFFFA726))),
          ]),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Next Booking Available', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 4),
          Text('You can book on: $nextDate', style: const TextStyle(fontSize: 12, color: Colors.white60)),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (25 - daysLeft) / 25,
            backgroundColor: Colors.white10,
            color: const Color(0xFFFFA726),
            borderRadius: BorderRadius.circular(4),
          ),
        ])),
      ]),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F3460),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: const Color(0xFFFF6B35), size: 22),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
      ]),
    ));
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0F3460),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(children: [
          Icon(icon, color: const Color(0xFFFF6B35), size: 28),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70), textAlign: TextAlign.center),
        ]),
      ),
    ));
  }
}
