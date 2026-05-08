import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../widgets/status_badge.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final List<String?> _statuses = [null, 'pending', 'confirmed', 'out_for_delivery', 'delivered', 'cancelled'];
  final List<String> _labels   = ['All', 'Pending', 'Confirmed', 'On Way', 'Delivered', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _statuses.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          labelColor: const Color(0xFFFF6B35),
          unselectedLabelColor: Colors.white38,
          indicatorColor: const Color(0xFFFF6B35),
          labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: _labels.map((l) => Tab(text: l)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: _statuses.map((s) => _BookingList(status: s)).toList(),
      ),
    );
  }
}

class _BookingList extends StatefulWidget {
  final String? status;
  const _BookingList({this.status});

  @override
  State<_BookingList> createState() => _BookingListState();
}

class _BookingListState extends State<_BookingList> {
  List<BookingModel> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await BookingService.getBookings(status: widget.status);
    if (!mounted) return;
    setState(() { _loading = false; _bookings = list; });
  }

  Future<void> _cancel(BookingModel b) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0F3460),
        title: const Text('Cancel Booking?', style: TextStyle(color: Colors.white)),
        content: Text('Cancel booking ${b.bookingId}?', style: const TextStyle(color: Colors.white60)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirm == true) {
      final res = await BookingService.cancelBooking(b.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res['message']),
          backgroundColor: res['success'] == true ? const Color(0xFF66BB6A) : Colors.redAccent,
        ));
        if (res['success'] == true) _load();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)));
    if (_bookings.isEmpty) return _emptyState();

    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFFFF6B35),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _bookings.length,
        itemBuilder: (_, i) {
          final b = _bookings[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F3460),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFE94560)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(b.bookingId, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                  Text(b.cylinderName ?? '', style: const TextStyle(fontSize: 12, color: Colors.white60)),
                ])),
                StatusBadge(status: b.status),
              ]),
              const SizedBox(height: 12),
              const Divider(color: Colors.white10),
              const SizedBox(height: 8),
              _infoRow(Icons.calendar_today_outlined, 'Booked', b.bookingDate),
              if (b.preferredDeliveryDate != null)
                _infoRow(Icons.local_shipping_outlined, 'Delivery', b.preferredDeliveryDate!),
              _infoRow(Icons.currency_rupee_rounded, 'Amount', '₹${b.totalAmount.toStringAsFixed(2)}'),
              if (b.deliveryAgentName != null)
                _infoRow(Icons.person_outline_rounded, 'Agent', b.deliveryAgentName!),
              if (b.otpCode != null && b.isActive)
                _infoRow(Icons.lock_rounded, 'OTP', b.otpCode!, highlight: true),
              const SizedBox(height: 12),
              Row(children: [
                if (b.isOutForDelivery)
                  Expanded(child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/user/tracking',
                      arguments: {'id': b.id, 'booking_id': b.bookingId,
                        'delivery_lat': b.deliveryLat, 'delivery_lng': b.deliveryLng,
                        'status': b.status}),
                    icon: const Icon(Icons.map_rounded, size: 16),
                    label: const Text('Track'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFAB47BC)),
                  )),
                if (b.isOutForDelivery) const SizedBox(width: 8),
                if (b.canCancel)
                  Expanded(child: OutlinedButton(
                    onPressed: () => _cancel(b),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancel'),
                  )),
              ]),
            ]),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {bool highlight = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      Icon(icon, size: 14, color: Colors.white38),
      const SizedBox(width: 6),
      Text('$label: ', style: const TextStyle(color: Colors.white38, fontSize: 12)),
      Text(value, style: TextStyle(
        color: highlight ? const Color(0xFFFFA726) : Colors.white70,
        fontSize: 12,
        fontWeight: highlight ? FontWeight.w700 : FontWeight.normal,
        letterSpacing: highlight ? 4 : 0,
      )),
    ]),
  );

  Widget _emptyState() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.receipt_long_outlined, size: 64, color: Colors.white.withOpacity(0.2)),
    const SizedBox(height: 16),
    Text('No bookings found', style: GoogleFonts.poppins(fontSize: 16, color: Colors.white60)),
    const SizedBox(height: 8),
    const Text('Your bookings will appear here', style: TextStyle(color: Colors.white38, fontSize: 13)),
  ]));
}
