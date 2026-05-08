import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class BookGasScreen extends StatefulWidget {
  const BookGasScreen({super.key});

  @override
  State<BookGasScreen> createState() => _BookGasScreenState();
}

class _BookGasScreenState extends State<BookGasScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _addressCtrl  = TextEditingController();
  final _cityCtrl     = TextEditingController();
  final _pincodeCtrl  = TextEditingController();
  final _notesCtrl    = TextEditingController();

  List<CylinderModel> _cylinders = [];
  CylinderModel? _selectedCylinder;
  DateTime? _deliveryDate;
  bool _loadingCylinders = true;
  bool _canBook = true;
  String? _nextBookDate;
  int _daysRemaining = 0;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEligibility();
  }

  Future<void> _loadEligibility() async {
    final res = await BookingService.checkEligibility();
    if (!mounted) return;
    setState(() {
      _loadingCylinders = false;
      _canBook        = res['data']?['can_book'] ?? true;
      _nextBookDate   = res['data']?['next_booking_date'];
      _daysRemaining  = res['data']?['days_remaining'] ?? 0;
      if (res['data']?['cylinders'] != null) {
        _cylinders = (res['data']['cylinders'] as List).map((c) => CylinderModel.fromJson(c)).toList();
        if (_cylinders.isNotEmpty) _selectedCylinder = _cylinders.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 14)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: Color(0xFFFF6B35), surface: Color(0xFF0F3460)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCylinder == null) {
      setState(() => _error = 'Please select a cylinder.');
      return;
    }
    if (_deliveryDate == null) {
      setState(() => _error = 'Please select preferred delivery date.');
      return;
    }
    setState(() { _submitting = true; _error = null; });

    final res = await BookingService.createBooking({
      'cylinder_id':             _selectedCylinder!.id,
      'delivery_address':        _addressCtrl.text.trim(),
      'delivery_city':           _cityCtrl.text.trim(),
      'delivery_pincode':        _pincodeCtrl.text.trim(),
      'preferred_delivery_date': _deliveryDate!.toIso8601String().split('T').first,
      'notes':                   _notesCtrl.text.trim(),
    });

    if (!mounted) return;
    setState(() => _submitting = false);

    if (res['success'] == true) {
      final bookingId = res['data']['booking_id'];
      final otp       = res['data']['otp_code'];
      _showSuccessDialog(bookingId, otp);
    } else {
      setState(() => _error = res['message']);
    }
  }

  void _showSuccessDialog(String bookingId, String otp) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0F3460),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF66BB6A), size: 64),
          const SizedBox(height: 16),
          Text('Booking Placed!', style: GoogleFonts.poppins(
            fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white,
          )),
          const SizedBox(height: 8),
          Text('Booking ID', style: const TextStyle(color: Colors.white60, fontSize: 12)),
          Text(bookingId, style: GoogleFonts.poppins(
            fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B35),
          )),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFA726).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(children: [
              Text('Delivery OTP', style: const TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 4),
              Text(otp, style: GoogleFonts.poppins(
                fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFFFFA726),
                letterSpacing: 8,
              )),
              Text('Share this OTP with the delivery agent', style: const TextStyle(fontSize: 11, color: Colors.white38)),
            ]),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/user/bookings');
            },
            child: const Text('View Bookings'),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Gas Cylinder')),
      body: _loadingCylinders
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : !_canBook
              ? _cantBookView()
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (_error != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                        ),

                      // Cylinder selector
                      _sectionLabel('Select Cylinder Type'),
                      ..._cylinders.map((c) => _cylinderCard(c)),
                      const SizedBox(height: 20),

                      // Delivery date
                      _sectionLabel('Preferred Delivery Date'),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F3460),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(children: [
                            const Icon(Icons.calendar_today_rounded, color: Color(0xFFFF6B35), size: 22),
                            const SizedBox(width: 12),
                            Text(
                              _deliveryDate == null
                                  ? 'Select date'
                                  : '${_deliveryDate!.day}/${_deliveryDate!.month}/${_deliveryDate!.year}',
                              style: TextStyle(
                                color: _deliveryDate == null ? Colors.white38 : Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Delivery address
                      _sectionLabel('Delivery Address'),
                      CustomTextField(controller: _addressCtrl, label: 'Full Address',
                        prefixIcon: Icons.home_outlined, maxLines: 2,
                        validator: (v) => v!.isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: CustomTextField(controller: _cityCtrl, label: 'City',
                          prefixIcon: Icons.location_city_outlined,
                          validator: (v) => v!.isEmpty ? 'Required' : null)),
                        const SizedBox(width: 12),
                        Expanded(child: CustomTextField(controller: _pincodeCtrl, label: 'Pincode',
                          prefixIcon: Icons.pin_drop_outlined, keyboardType: TextInputType.number,
                          validator: (v) => v!.length < 6 ? 'Invalid' : null)),
                      ]),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _notesCtrl, label: 'Notes (optional)',
                        prefixIcon: Icons.notes_rounded, maxLines: 2),
                      const SizedBox(height: 32),

                      // Price summary
                      if (_selectedCylinder != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F3460),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.3)),
                          ),
                          child: Row(children: [
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Total Amount', style: const TextStyle(color: Colors.white60, fontSize: 13)),
                              Text('₹${_selectedCylinder!.price.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFFFF6B35))),
                            ])),
                            const Icon(Icons.currency_rupee_rounded, color: Colors.white38),
                          ]),
                        ),
                      const SizedBox(height: 20),
                      CustomButton(text: 'Confirm Booking', onPressed: _submit, isLoading: _submitting,
                        icon: Icons.check_rounded),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
    );
  }

  Widget _cantBookView() {
    return Center(child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.schedule_rounded, size: 80, color: const Color(0xFFFFA726).withOpacity(0.5)),
        const SizedBox(height: 24),
        Text('Not Eligible Yet', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 12),
        Text('You can book gas once every 25 days.\nNext booking available on:',
          textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 12),
        Text(_nextBookDate ?? '', style: GoogleFonts.poppins(
          fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFFFF6B35))),
        const SizedBox(height: 8),
        Text('$_daysRemaining days remaining', style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Go Back'),
        ),
      ]),
    ));
  }

  Widget _cylinderCard(CylinderModel c) {
    final selected = _selectedCylinder?.id == c.id;
    return GestureDetector(
      onTap: () => setState(() => _selectedCylinder = c),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFF6B35).withOpacity(0.15) : const Color(0xFF0F3460),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? const Color(0xFFFF6B35) : Colors.white12, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFF6B35).withOpacity(0.2) : Colors.white10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.propane_tank_rounded, color: selected ? const Color(0xFFFF6B35) : Colors.white38, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
            Text(c.weight, style: const TextStyle(color: Colors.white60, fontSize: 12)),
            if (c.description != null)
              Text(c.description!, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('₹${c.price.toStringAsFixed(0)}', style: GoogleFonts.poppins(
              fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFFFF6B35))),
            if (c.subsidizedPrice != null)
              Text('Sub: ₹${c.subsidizedPrice!.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: Colors.white38)),
          ]),
          if (selected) ...[
            const SizedBox(width: 8),
            const Icon(Icons.check_circle_rounded, color: Color(0xFFFF6B35), size: 22),
          ],
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B35))),
  );
}
