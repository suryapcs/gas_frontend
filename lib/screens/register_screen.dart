import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _pinCtrl     = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final res = await AuthService.register({
      'name':    _nameCtrl.text.trim(),
      'email':   _emailCtrl.text.trim(),
      'phone':   _phoneCtrl.text.trim(),
      'password':_passCtrl.text,
      'address': _addressCtrl.text.trim(),
      'city':    _cityCtrl.text.trim(),
      'pincode': _pinCtrl.text.trim(),
    });
    if (!mounted) return;
    setState(() => _loading = false);
    if (res['success'] == true) {
      final user = UserModel.fromJson(res['data']);
      context.read<AppState>().setUser(user);
      Navigator.pushReplacementNamed(context, '/user/dashboard');
    } else {
      setState(() => _error = res['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Create Account', style: GoogleFonts.poppins(
                      fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white,
                    )),
                    RichText(text: TextSpan(children: [
                      TextSpan(text: 'Join ', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white60)),
                      TextSpan(text: 'GasFlow', style: GoogleFonts.poppins(fontSize: 12, color: Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
                    ])),
                  ]),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(children: [
                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                        ),
                        const SizedBox(height: 16),
                      ],
                      _sectionLabel('Personal Info'),
                      CustomTextField(controller: _nameCtrl, label: 'Full Name',
                          prefixIcon: Icons.person_outline, validator: (v) => v!.isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _emailCtrl, label: 'Email',
                          prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress,
                          validator: (v) => v!.isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _phoneCtrl, label: 'Phone Number',
                          prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone,
                          validator: (v) => v!.length < 10 ? 'Enter valid phone' : null),
                      const SizedBox(height: 12),
                      CustomTextField(controller: _passCtrl, label: 'Password',
                          prefixIcon: Icons.lock_outline, obscureText: _obscure,
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                          validator: (v) => v!.length < 6 ? 'Min 6 characters' : null),
                      const SizedBox(height: 20),
                      _sectionLabel('Delivery Address'),
                      CustomTextField(controller: _addressCtrl, label: 'Address',
                          prefixIcon: Icons.home_outlined, maxLines: 2,
                          validator: (v) => v!.isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: CustomTextField(controller: _cityCtrl, label: 'City',
                            prefixIcon: Icons.location_city_outlined,
                            validator: (v) => v!.isEmpty ? 'Required' : null)),
                        const SizedBox(width: 12),
                        Expanded(child: CustomTextField(controller: _pinCtrl, label: 'Pincode',
                            prefixIcon: Icons.pin_drop_outlined, keyboardType: TextInputType.number,
                            validator: (v) => v!.length < 6 ? 'Required' : null)),
                      ]),
                      const SizedBox(height: 32),
                      CustomButton(text: 'Create Account', onPressed: _register, isLoading: _loading),
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(text, style: GoogleFonts.poppins(
        fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B35),
      )),
    ),
  );
}
