import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/booking_service.dart';
import '../../widgets/status_badge.dart';

class TrackingScreen extends StatefulWidget {
  final Map booking;
  const TrackingScreen({super.key, required this.booking});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final MapController _mapCtrl = MapController();
  Map<String, dynamic>? _trackingData;
  Map<String, dynamic>? _bookingInfo;
  bool _loading = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadTracking();
    // Auto-refresh every 15 seconds for live tracking
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) => _loadTracking());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadTracking() async {
    final bookingId = widget.booking['id'] ?? widget.booking['booking_db_id'];
    if (bookingId == null) return;
    final res = await BookingService.getTracking(bookingId);
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _loading      = false;
        _bookingInfo  = res['data']['booking'];
        _trackingData = res['data']['tracking'];
      });
      // Move map to agent position
      if (_trackingData != null) {
        final lat = double.tryParse(_trackingData!['agent_lat'].toString()) ?? 13.08;
        final lng = double.tryParse(_trackingData!['agent_lng'].toString()) ?? 80.27;
        _mapCtrl.move(LatLng(lat, lng), 14);
      }
    } else {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deliveryLat = double.tryParse(widget.booking['delivery_lat']?.toString() ?? '') ?? 13.0827;
    final deliveryLng = double.tryParse(widget.booking['delivery_lng']?.toString() ?? '') ?? 80.2707;
    final agentLat = double.tryParse(_trackingData?['agent_lat']?.toString() ?? '') ?? 13.09;
    final agentLng = double.tryParse(_trackingData?['agent_lng']?.toString() ?? '') ?? 80.28;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.booking['booking_id']?.toString() ?? 'Track Order'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _loadTracking),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : Column(children: [
              // Status bar
              Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFF0F3460),
                child: Row(children: [
                  StatusBadge(status: _bookingInfo?['status'] ?? widget.booking['status'] ?? 'out_for_delivery'),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    _trackingData?['status_message'] ?? 'Agent is on the way',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  )),
                  Text('Auto-refreshes',
                    style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ]),
              ),

              // Map
              Expanded(
                flex: 3,
                child: FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(
                    initialCenter: LatLng(agentLat, agentLng),
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.gasbook.app',
                    ),
                    MarkerLayer(markers: [
                      // Delivery agent marker
                      Marker(
                        point: LatLng(agentLat, agentLng),
                        width: 60, height: 60,
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFAB47BC),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: const Color(0xFFAB47BC).withOpacity(0.4), blurRadius: 8)],
                            ),
                            child: const Icon(Icons.local_shipping_rounded, color: Colors.white, size: 20),
                          ),
                          const Text('Agent', style: TextStyle(color: Color(0xFFAB47BC), fontSize: 10, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                      // Delivery destination marker
                      Marker(
                        point: LatLng(deliveryLat, deliveryLng),
                        width: 60, height: 60,
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF66BB6A),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: const Color(0xFF66BB6A).withOpacity(0.4), blurRadius: 8)],
                            ),
                            child: const Icon(Icons.home_rounded, color: Colors.white, size: 20),
                          ),
                          const Text('You', style: TextStyle(color: Color(0xFF66BB6A), fontSize: 10, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ]),
                  ],
                ),
              ),

              // Info panel
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF0F3460),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(children: [
                  Container(width: 40, height: 4, decoration: BoxDecoration(
                    color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 16),
                  if (_bookingInfo?['delivery_agent_name'] != null)
                    Row(children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
                        child: const Icon(Icons.person_rounded, color: Colors.white70),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Delivery Agent', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        Text(_bookingInfo!['delivery_agent_name'], style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                        if (_bookingInfo?['delivery_agent_phone'] != null)
                          Text(_bookingInfo!['delivery_agent_phone'], style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      ])),
                    ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    _infoTile(Icons.location_on_rounded, 'Deliver to',
                      _bookingInfo?['delivery_address'] ?? widget.booking['delivery_address'] ?? ''),
                  ]),
                  const SizedBox(height: 16),
                  // OTP
                  if (_bookingInfo?['otp_code'] != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFA726).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFA726).withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.lock_rounded, color: Color(0xFFFFA726), size: 20),
                        const SizedBox(width: 12),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Delivery OTP', style: TextStyle(color: Colors.white60, fontSize: 11)),
                          Text(_bookingInfo!['otp_code'], style: GoogleFonts.poppins(
                            fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFFFFA726),
                            letterSpacing: 8,
                          )),
                        ]),
                      ]),
                    ),
                ]),
              ),
            ]),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) => Row(children: [
    Icon(icon, color: const Color(0xFFFF6B35), size: 18),
    const SizedBox(width: 8),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 13),
        overflow: TextOverflow.ellipsis),
    ]),
  ]);
}
