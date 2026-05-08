import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _pinCtrl     = TextEditingController();
  String _role = 'customer';
  bool _loading = false;
  String? _error;
  String? _success;

  void _generatePassword() {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final pwd = List.generate(8, (i) => chars[(DateTime.now().millisecondsSinceEpoch + i * 7) % chars.length]).join();
    setState(() => _passCtrl.text = pwd);
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; _success = null; });
    final res = await AdminService.createUser({
      'name':    _nameCtrl.text.trim(),
      'email':   _emailCtrl.text.trim(),
      'phone':   _phoneCtrl.text.trim(),
      'password':_passCtrl.text,
      'address': _addressCtrl.text.trim(),
      'city':    _cityCtrl.text.trim(),
      'pincode': _pinCtrl.text.trim(),
      'role':    _role,
    });
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res['success'] == true) {
        _success = 'User created!\nConsumer No: ${res['data']['consumer_number']}\nLogin: ${_emailCtrl.text} / ${_passCtrl.text}';
        _nameCtrl.clear(); _emailCtrl.clear(); _phoneCtrl.clear();
        _passCtrl.clear(); _addressCtrl.clear(); _cityCtrl.clear(); _pinCtrl.clear();
      } else {
        _error = res['message'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New User')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            if (_error != null)
              Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                child: Text(_error!, style: const TextStyle(color: Colors.redAccent))),
            if (_success != null)
              Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF66BB6A).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF66BB6A).withOpacity(0.4))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [
                    Icon(Icons.check_circle_rounded, color: Color(0xFF66BB6A), size: 18),
                    SizedBox(width: 8),
                    Text('User Created Successfully!', style: TextStyle(color: Color(0xFF66BB6A), fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 8),
                  Text(_success!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ])),

            _sectionLabel('Role'),
            Row(children: [
              _roleBtn('customer', 'Customer', Icons.person_rounded),
              const SizedBox(width: 12),
              _roleBtn('admin', 'Admin', Icons.admin_panel_settings_rounded),
            ]),
            const SizedBox(height: 20),

            _sectionLabel('Personal Info'),
            CustomTextField(controller: _nameCtrl, label: 'Full Name', prefixIcon: Icons.person_outline,
              validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            CustomTextField(controller: _emailCtrl, label: 'Email', prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress, validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            CustomTextField(controller: _phoneCtrl, label: 'Phone', prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone, validator: (v) => v!.length < 10 ? 'Invalid phone' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: CustomTextField(controller: _passCtrl, label: 'Password', prefixIcon: Icons.lock_outline,
                validator: (v) => v!.length < 6 ? 'Min 6 chars' : null)),
              const SizedBox(width: 10),
              IconButton(
                onPressed: _generatePassword,
                icon: const Icon(Icons.auto_fix_high_rounded, color: Color(0xFFFF6B35)),
                tooltip: 'Auto-generate password',
              ),
            ]),
            const SizedBox(height: 20),

            _sectionLabel('Address'),
            CustomTextField(controller: _addressCtrl, label: 'Address', prefixIcon: Icons.home_outlined,
              maxLines: 2, validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: CustomTextField(controller: _cityCtrl, label: 'City', prefixIcon: Icons.location_city_outlined,
                validator: (v) => v!.isEmpty ? 'Required' : null)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _pinCtrl, label: 'Pincode', prefixIcon: Icons.pin_drop_outlined,
                keyboardType: TextInputType.number, validator: (v) => v!.length < 6 ? 'Invalid' : null)),
            ]),
            const SizedBox(height: 32),
            CustomButton(text: 'Create User', onPressed: _create, isLoading: _loading, icon: Icons.person_add_rounded),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _roleBtn(String value, String label, IconData icon) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() => _role = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _role == value ? const Color(0xFFFF6B35).withOpacity(0.15) : const Color(0xFF0F3460),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _role == value ? const Color(0xFFFF6B35) : Colors.white12, width: _role == value ? 2 : 1),
        ),
        child: Column(children: [
          Icon(icon, color: _role == value ? const Color(0xFFFF6B35) : Colors.white38, size: 28),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: _role == value ? const Color(0xFFFF6B35) : Colors.white60, fontWeight: FontWeight.w600)),
        ]),
      ),
    ),
  );

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Align(alignment: Alignment.centerLeft,
      child: Text(text, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B35)))),
  );
}
