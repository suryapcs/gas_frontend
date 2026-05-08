import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';
import '../../widgets/status_badge.dart';

class ManageBookingsScreen extends StatefulWidget {
  const ManageBookingsScreen({super.key});

  @override
  State<ManageBookingsScreen> createState() => _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends State<ManageBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _statuses = [null, 'pending', 'confirmed', 'out_for_delivery', 'delivered', 'cancelled'];
  final _labels   = ['All', 'Pending', 'Confirmed', 'On Way', 'Delivered', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _statuses.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Bookings'),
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
        children: _statuses.map((s) => _AdminBookingList(status: s)).toList(),
      ),
    );
  }
}

class _AdminBookingList extends StatefulWidget {
  final String? status;
  const _AdminBookingList({this.status});

  @override
  State<_AdminBookingList> createState() => _AdminBookingListState();
}

class _AdminBookingListState extends State<_AdminBookingList> {
  List _bookings = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await AdminService.getAllBookings(status: widget.status, search: _searchCtrl.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _bookings = res['data']?['bookings'] ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _searchCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search by booking ID, name, phone...',
            prefixIcon: const Icon(Icons.search, color: Colors.white38),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear, color: Colors.white38),
                    onPressed: () { _searchCtrl.clear(); _load(); })
                : null,
          ),
          onSubmitted: (_) => _load(),
        ),
      ),
      if (_loading)
        const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35))))
      else if (_bookings.isEmpty)
        const Expanded(child: Center(child: Text('No bookings', style: TextStyle(color: Colors.white60))))
      else
        Expanded(child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFFFF6B35),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _bookings.length,
            itemBuilder: (_, i) {
              final b = _bookings[i];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/admin/bookings/detail', arguments: b)
                    .then((_) => _load()),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F3460),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(b['booking_id'] ?? '',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
                      StatusBadge(status: b['status'] ?? 'pending'),
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.person_outline, size: 13, color: Colors.white38),
                      const SizedBox(width: 4),
                      Text(b['customer_name'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      const SizedBox(width: 10),
                      const Icon(Icons.phone_outlined, size: 13, color: Colors.white38),
                      const SizedBox(width: 4),
                      Text(b['customer_phone'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.local_fire_department_rounded, size: 13, color: Color(0xFFFF6B35)),
                      const SizedBox(width: 4),
                      Text(b['cylinder_name'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      const Spacer(),
                      Text('₹${b['total_amount'] ?? 0}',
                        style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.w700)),
                    ]),
                  ]),
                ),
              );
            },
          ),
        )),
    ]);
  }
}
