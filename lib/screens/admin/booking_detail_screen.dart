import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';
import '../../widgets/custom_text_field.dart';

class BookingDetailScreen extends StatefulWidget {
  final Map booking;
  const BookingDetailScreen({super.key, required this.booking});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late String _status;
  final _agentNameCtrl  = TextEditingController();
  final _agentPhoneCtrl = TextEditingController();
  final _adminNotesCtrl = TextEditingController();
  final _agentLatCtrl   = TextEditingController();
  final _agentLngCtrl   = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    _status = b['status'] ?? 'pending';
    _agentNameCtrl.text  = b['delivery_agent_name'] ?? '';
    _agentPhoneCtrl.text = b['delivery_agent_phone'] ?? '';
    _adminNotesCtrl.text = b['admin_notes'] ?? '';
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final res = await AdminService.updateBookingStatus({
      'booking_db_id':        widget.booking['id'],
      'status':               _status,
      'delivery_agent_name':  _agentNameCtrl.text.trim(),
      'delivery_agent_phone': _agentPhoneCtrl.text.trim(),
      'admin_notes':          _adminNotesCtrl.text.trim(),
    });

    // Update tracking if out_for_delivery
    if (_status == 'out_for_delivery' && _agentLatCtrl.text.isNotEmpty) {
      await _updateLocation();
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _saving = false);
    if (res['success'] == true) {
      messenger.showSnackBar(SnackBar(
        content: Text(res['message']),
        backgroundColor: const Color(0xFF66BB6A),
      ));
      nav.pop();
    } else {
      messenger.showSnackBar(SnackBar(
        content: Text(res['message'] ?? 'Update failed'),
        backgroundColor: Colors.redAccent,
      ));
    }
  }

  Future<void> _updateLocation() async {
    final lat = double.tryParse(_agentLatCtrl.text);
    final lng = double.tryParse(_agentLngCtrl.text);
    if (lat == null || lng == null) return;
    await AdminService.updateLocation(
      bookingId: widget.booking['id'],
      lat: lat,
      lng: lng,
      statusMessage: 'Agent is on the way',
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return Scaffold(
      appBar: AppBar(title: Text(b['booking_id'] ?? 'Booking Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Booking summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F3460),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(children: [
              _row('Booking ID', b['booking_id'] ?? ''),
              _row('Customer', b['customer_name'] ?? ''),
              _row('Phone', b['customer_phone'] ?? ''),
              _row('Consumer No', b['consumer_number'] ?? ''),
              _row('Cylinder', '${b['cylinder_name']} (${b['weight']})'),
              _row('Booked Date', b['booking_date'] ?? ''),
              _row('Preferred Delivery', b['preferred_delivery_date'] ?? '-'),
              _row('Address', b['delivery_address'] ?? ''),
              _row('Amount', '₹${b['total_amount'] ?? 0}'),
              _row('Payment', b['payment_status'] ?? ''),
              _row('OTP Code', b['otp_code'] ?? '-'),
            ]),
          ),
          const SizedBox(height: 20),

          // Update status
          _sectionLabel('Update Booking Status'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            'pending', 'confirmed', 'out_for_delivery', 'delivered', 'cancelled',
          ].map((s) => GestureDetector(
            onTap: () => setState(() => _status = s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _status == s ? const Color(0xFFFF6B35).withOpacity(0.2) : const Color(0xFF0F3460),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _status == s ? const Color(0xFFFF6B35) : Colors.white12),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (_status == s) const Icon(Icons.check_circle_rounded, color: Color(0xFFFF6B35), size: 14),
                if (_status == s) const SizedBox(width: 4),
                Text(s.replaceAll('_', ' '), style: TextStyle(
                  color: _status == s ? const Color(0xFFFF6B35) : Colors.white60, fontSize: 12,
                  fontWeight: _status == s ? FontWeight.w600 : FontWeight.normal,
                )),
              ]),
            ),
          )).toList()),
          const SizedBox(height: 20),

          // Agent info
          _sectionLabel('Delivery Agent'),
          CustomTextField(controller: _agentNameCtrl, label: 'Agent Name', prefixIcon: Icons.person_outline),
          const SizedBox(height: 12),
          CustomTextField(controller: _agentPhoneCtrl, label: 'Agent Phone', prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone),

          // Location (if out_for_delivery)
          if (_status == 'out_for_delivery') ...[
            const SizedBox(height: 20),
            _sectionLabel('Agent Location (for tracking)'),
            Row(children: [
              Expanded(child: CustomTextField(controller: _agentLatCtrl, label: 'Latitude',
                prefixIcon: Icons.gps_fixed_rounded, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _agentLngCtrl, label: 'Longitude',
                prefixIcon: Icons.gps_not_fixed_rounded, keyboardType: TextInputType.number)),
            ]),
          ],

          const SizedBox(height: 12),
          CustomTextField(controller: _adminNotesCtrl, label: 'Admin Notes', prefixIcon: Icons.notes_rounded,
            maxLines: 3),
          const SizedBox(height: 24),

          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_rounded, size: 18),
            label: Text(_saving ? 'Saving...' : 'Update Booking'),
          )),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12))),
      Expanded(child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
    ]),
  );

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B35))),
  );
}
