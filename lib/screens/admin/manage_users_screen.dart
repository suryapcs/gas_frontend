import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  List _users = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  String _role = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await AdminService.getAllUsers(search: _searchCtrl.text, role: _role);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _users = res['data']?['users'] ?? [];
    });
  }

  Future<void> _toggleActive(Map user) async {
    final newStatus = (user['is_active'] == 1 || user['is_active'] == true) ? 0 : 1;
    await AdminService.updateUser({'id': user['id'], 'is_active': newStatus});
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded),
            onPressed: () => Navigator.pushNamed(context, '/admin/users/create').then((_) => _load()),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.white38),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, color: Colors.white38),
                        onPressed: () { _searchCtrl.clear(); _load(); })
                    : null,
              ),
              onSubmitted: (_) => _load(),
              onChanged: (v) { if (v.isEmpty) _load(); },
            )),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0F3460), borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _role.isEmpty ? null : _role,
                  hint: const Text('Role', style: TextStyle(color: Colors.white38, fontSize: 13)),
                  dropdownColor: const Color(0xFF0F3460),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: const [
                    DropdownMenuItem(value: '', child: Text('All')),
                    DropdownMenuItem(value: 'customer', child: Text('Customers')),
                    DropdownMenuItem(value: 'admin', child: Text('Admins')),
                  ],
                  onChanged: (v) { setState(() => _role = v ?? ''); _load(); },
                ),
              ),
            ),
          ]),
        ),
        if (_loading)
          const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35))))
        else if (_users.isEmpty)
          const Expanded(child: Center(child: Text('No users found', style: TextStyle(color: Colors.white60))))
        else
          Expanded(child: RefreshIndicator(
            onRefresh: _load,
            color: const Color(0xFFFF6B35),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _users.length,
              itemBuilder: (_, i) {
                final u = _users[i];
                final isActive = u['is_active'] == 1 || u['is_active'] == true;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F3460),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: u['role'] == 'admin'
                            ? const Color(0xFFFF6B35).withOpacity(0.2)
                            : const Color(0xFF42A5F5).withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Text(
                        (u['name'] ?? 'U')[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          color: u['role'] == 'admin' ? const Color(0xFFFF6B35) : const Color(0xFF42A5F5),
                        ),
                      )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(u['name'] ?? '', style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                      Text(u['email'] ?? '', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                      Text('${u['consumer_number'] ?? ''} • ${u['phone'] ?? ''}',
                        style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    ])),
                    Column(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: u['role'] == 'admin'
                              ? const Color(0xFFFF6B35).withOpacity(0.15)
                              : const Color(0xFF42A5F5).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(u['role'] ?? '',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                            color: u['role'] == 'admin' ? const Color(0xFFFF6B35) : const Color(0xFF42A5F5))),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () => _toggleActive(u),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFF66BB6A).withOpacity(0.15) : Colors.redAccent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(isActive ? 'Active' : 'Disabled',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                              color: isActive ? const Color(0xFF66BB6A) : Colors.redAccent)),
                        ),
                      ),
                    ]),
                  ]),
                );
              },
            ),
          )),
      ]),
    );
  }
}
