import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../main.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await AdminService.getAnalytics();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res['success'] == true) _data = res['data'];
    });
  }

  Future<void> _logout() async {
    final nav = Navigator.of(context);
    await AuthService.logout();
    context.read<AppState>().clearUser();
    nav.pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(children: [
          Text('GasFlow Admin', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          Text('Control Panel', style: const TextStyle(fontSize: 11, color: Colors.white60)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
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
          if (i == 1) Navigator.pushNamed(context, '/admin/bookings');
          if (i == 2) Navigator.pushNamed(context, '/admin/users');
          if (i == 3) Navigator.pushNamed(context, '/admin/analytics');
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Analytics'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final d = _data ?? {};
    final recent = (d['recent_bookings'] as List? ?? []);

    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFFFF6B35),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Revenue card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B35), Color(0xFFE94560)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: const Color(0xFFFF6B35).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Total Revenue', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                Text('₹${(d['total_revenue'] ?? 0).toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 4),
                Text('This month: ₹${(d['month_revenue'] ?? 0).toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70)),
              ])),
              const Icon(Icons.currency_rupee_rounded, size: 48, color: Colors.white30),
            ]),
          ),
          const SizedBox(height: 20),

          // Stats grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              _statCard('Total Users', '${d['total_users'] ?? 0}', Icons.people_rounded, const Color(0xFF42A5F5)),
              _statCard('Total Bookings', '${d['total_bookings'] ?? 0}', Icons.receipt_long_rounded, const Color(0xFFFF6B35)),
              _statCard('Pending', '${d['pending'] ?? 0}', Icons.hourglass_empty_rounded, const Color(0xFFFFA726)),
              _statCard('Delivered', '${d['delivered'] ?? 0}', Icons.done_all_rounded, const Color(0xFF66BB6A)),
              _statCard("Today's Bookings", '${d['today_bookings'] ?? 0}', Icons.today_rounded, const Color(0xFFAB47BC)),
            ],
          ),
          const SizedBox(height: 20),

          // Quick actions
          Text("Quick Actions", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 12),
          Row(children: [
            _quickAction('Manage\nBookings', Icons.receipt_long_rounded, const Color(0xFFFF6B35),
              () => Navigator.pushNamed(context, '/admin/bookings')),
            const SizedBox(width: 10),
            _quickAction('Manage\nUsers', Icons.people_rounded, const Color(0xFF42A5F5),
              () => Navigator.pushNamed(context, '/admin/users')),
            const SizedBox(width: 10),
            _quickAction('Create\nUser', Icons.person_add_rounded, const Color(0xFF66BB6A),
              () => Navigator.pushNamed(context, '/admin/users/create')),
            const SizedBox(width: 10),
            _quickAction('Analytics', Icons.bar_chart_rounded, const Color(0xFFAB47BC),
              () => Navigator.pushNamed(context, '/admin/analytics')),
          ]),
          const SizedBox(height: 20),

          // Recent bookings
          Text('Recent Bookings', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 12),
          ...recent.take(5).map((b) => _recentBookingTile(b)),
        ]),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F3460),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
      ]),
    );
  }

  Widget _quickAction(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center),
        ]),
      ),
    ));
  }

  Widget _recentBookingTile(Map b) {
    final statusColors = {
      'pending': const Color(0xFFFFA726),
      'confirmed': const Color(0xFF42A5F5),
      'out_for_delivery': const Color(0xFFAB47BC),
      'delivered': const Color(0xFF66BB6A),
      'cancelled': const Color(0xFFEF5350),
    };
    final color = statusColors[b['status']] ?? Colors.grey;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F3460),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(children: [
        Container(width: 6, height: 40, decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(b['booking_id'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          Text('${b['customer_name']} • ${b['cylinder_name']}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ])),
        Text('₹${b['total_amount'] ?? 0}', style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
