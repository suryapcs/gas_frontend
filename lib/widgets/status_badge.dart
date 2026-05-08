import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  static const _colors = {
    'pending':          Color(0xFFFFA726),
    'confirmed':        Color(0xFF42A5F5),
    'out_for_delivery': Color(0xFFAB47BC),
    'delivered':        Color(0xFF66BB6A),
    'cancelled':        Color(0xFFEF5350),
  };

  static const _icons = {
    'pending':          Icons.hourglass_empty_rounded,
    'confirmed':        Icons.check_circle_outline_rounded,
    'out_for_delivery': Icons.local_shipping_rounded,
    'delivered':        Icons.done_all_rounded,
    'cancelled':        Icons.cancel_outlined,
  };

  static const _labels = {
    'pending':          'Pending',
    'confirmed':        'Confirmed',
    'out_for_delivery': 'Out for Delivery',
    'delivered':        'Delivered',
    'cancelled':        'Cancelled',
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[status] ?? Colors.grey;
    final icon  = _icons[status]  ?? Icons.info_outline;
    final label = _labels[status] ?? status;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(
          fontSize: 11, fontWeight: FontWeight.w600, color: color,
        )),
      ]),
    );
  }
}

class BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback? onTap;
  final Widget? trailing;

  const BookingCard({super.key, required this.booking, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
              child: const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(booking['booking_id'] ?? '', style: GoogleFonts.poppins(
                fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white,
              )),
              Text(booking['cylinder_name'] ?? booking['cylinder_weight'] ?? '',
                style: const TextStyle(fontSize: 12, color: Colors.white60)),
            ])),
            StatusBadge(status: booking['status'] ?? 'pending'),
          ]),
          const SizedBox(height: 12),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 12),
          Row(children: [
            _infoChip(Icons.calendar_today_outlined, booking['booking_date'] ?? ''),
            const SizedBox(width: 16),
            _infoChip(Icons.currency_rupee_rounded, '₹${booking['total_amount'] ?? 0}'),
          ]),
          if (trailing != null) ...[const SizedBox(height: 12), trailing!],
        ]),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 13, color: Colors.white38),
    const SizedBox(width: 4),
    Text(text, style: const TextStyle(fontSize: 12, color: Colors.white60)),
  ]);
}
