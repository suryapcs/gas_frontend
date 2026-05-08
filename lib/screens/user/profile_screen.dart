import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import '../../services/auth_service.dart';
import '../../config/api_config.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _pinCtrl     = TextEditingController();
  final _curPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  bool _saving = false;
  bool _showPasswordSection = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().user;
    if (user != null) {
      _nameCtrl.text    = user.name;
      _phoneCtrl.text   = user.phone;
      _addressCtrl.text = user.address ?? '';
      _cityCtrl.text    = user.city ?? '';
      _pinCtrl.text     = user.pincode ?? '';
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    final body = <String, dynamic>{
      'name':    _nameCtrl.text.trim(),
      'phone':   _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'city':    _cityCtrl.text.trim(),
      'pincode': _pinCtrl.text.trim(),
    };

    if (_showPasswordSection && _newPassCtrl.text.isNotEmpty) {
      body['current_password'] = _curPassCtrl.text;
      body['new_password']     = _newPassCtrl.text;
    }

    try {
      final res = await http.post(
        Uri.parse(ApiConfig.updateProfile),
        headers: {'Content-Type': 'application/json', 'X-Auth-Token': token},
        body: jsonEncode(body),
      );
      final data = jsonDecode(res.body);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(
        content: Text(data['message']),
        backgroundColor: data['success'] == true ? const Color(0xFF66BB6A) : Colors.redAccent,
      ));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
    }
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
        title: const Text('My Profile'),
        actions: [IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Avatar
          Center(child: Stack(children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFE94560)]),
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(
                (user?.name ?? 'U')[0].toUpperCase(),
                style: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white),
              )),
            ),
          ])),
          const SizedBox(height: 12),
          Text(user?.name ?? '', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          Text(user?.consumerNumber ?? '', style: const TextStyle(color: Color(0xFFFF6B35), fontSize: 13)),
          Text(user?.email ?? '', style: const TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 24),

          // Edit form
          _sectionLabel('Personal Information'),
          CustomTextField(controller: _nameCtrl, label: 'Full Name', prefixIcon: Icons.person_outline),
          const SizedBox(height: 12),
          CustomTextField(controller: _phoneCtrl, label: 'Phone', prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone),
          const SizedBox(height: 20),

          _sectionLabel('Delivery Address'),
          CustomTextField(controller: _addressCtrl, label: 'Address', prefixIcon: Icons.home_outlined, maxLines: 2),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: CustomTextField(controller: _cityCtrl, label: 'City', prefixIcon: Icons.location_city_outlined)),
            const SizedBox(width: 12),
            Expanded(child: CustomTextField(controller: _pinCtrl, label: 'Pincode', prefixIcon: Icons.pin_drop_outlined,
              keyboardType: TextInputType.number)),
          ]),
          const SizedBox(height: 20),

          // Change password toggle
          GestureDetector(
            onTap: () => setState(() => _showPasswordSection = !_showPasswordSection),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F3460), borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(children: [
                const Icon(Icons.lock_outline_rounded, color: Color(0xFFFF6B35), size: 20),
                const SizedBox(width: 12),
                const Expanded(child: Text('Change Password', style: TextStyle(color: Colors.white, fontSize: 14))),
                Icon(_showPasswordSection ? Icons.expand_less : Icons.expand_more, color: Colors.white38),
              ]),
            ),
          ),
          if (_showPasswordSection) ...[
            const SizedBox(height: 12),
            CustomTextField(controller: _curPassCtrl, label: 'Current Password',
              prefixIcon: Icons.lock_rounded, obscureText: true),
            const SizedBox(height: 12),
            CustomTextField(controller: _newPassCtrl, label: 'New Password',
              prefixIcon: Icons.lock_outline_rounded, obscureText: true),
          ],
          const SizedBox(height: 32),
          CustomButton(text: 'Save Changes', onPressed: _save, isLoading: _saving, icon: Icons.save_rounded),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Align(alignment: Alignment.centerLeft,
      child: Text(text, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B35)))),
  );
}
