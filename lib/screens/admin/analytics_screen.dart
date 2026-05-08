import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/admin_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await AdminService.getAnalytics();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res['success'] == true) _data = res['data'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF6B35)))
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final d = _data ?? {};
    final statusBreakdown = d['status_breakdown'] as List? ?? [];
    final last7 = d['last_7_days'] as List? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Revenue cards
        Row(children: [
          _metricCard('Total Revenue', '₹${(d['total_revenue'] ?? 0).toStringAsFixed(0)}',
            Icons.currency_rupee_rounded, const Color(0xFFFF6B35)),
          const SizedBox(width: 12),
          _metricCard('Month Revenue', '₹${(d['month_revenue'] ?? 0).toStringAsFixed(0)}',
            Icons.calendar_month_rounded, const Color(0xFF66BB6A)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _metricCard('Total Users', '${d['total_users'] ?? 0}', Icons.people_rounded, const Color(0xFF42A5F5)),
          const SizedBox(width: 12),
          _metricCard('Total Bookings', '${d['total_bookings'] ?? 0}', Icons.receipt_long_rounded, const Color(0xFFAB47BC)),
        ]),
        const SizedBox(height: 24),

        // Status pie chart
        Text('Bookings by Status', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 12),
        Container(
          height: 220,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF0F3460), borderRadius: BorderRadius.circular(16)),
          child: statusBreakdown.isEmpty
              ? const Center(child: Text('No data', style: TextStyle(color: Colors.white60)))
              : Row(children: [
                  Expanded(flex: 2, child: PieChart(PieChartData(
                    sections: _pieData(statusBreakdown),
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                  ))),
                  const SizedBox(width: 16),
                  Expanded(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: statusBreakdown.map<Widget>((s) => _legendItem(s)).toList(),
                  )),
                ]),
        ),
        const SizedBox(height: 24),

        // Last 7 days bar chart
        Text('Last 7 Days Bookings', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 12),
        Container(
          height: 180,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF0F3460), borderRadius: BorderRadius.circular(16)),
          child: last7.isEmpty
              ? const Center(child: Text('No data', style: TextStyle(color: Colors.white60)))
              : BarChart(BarChartData(
                  backgroundColor: Colors.transparent,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, m) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= last7.length) return const SizedBox.shrink();
                        final date = (last7[idx]['date'] ?? '').toString();
                        final parts = date.split('-');
                        return Text(parts.length >= 3 ? '${parts[2]}/${parts[1]}' : date,
                          style: const TextStyle(color: Colors.white38, fontSize: 10));
                      },
                    )),
                  ),
                  barGroups: last7.asMap().entries.map((e) => BarChartGroupData(
                    x: e.key,
                    barRods: [BarChartRodData(
                      toY: double.tryParse(e.value['count'].toString()) ?? 0,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFE94560)],
                        begin: Alignment.bottomCenter, end: Alignment.topCenter,
                      ),
                      width: 18, borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    )],
                  )).toList(),
                )),
        ),
        const SizedBox(height: 24),

        // Status summary list
        Text('Status Summary', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 12),
        ...statusBreakdown.map((s) {
          final color = _statusColor(s['status']);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F3460), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(child: Text(s['status'].toString().replaceAll('_', ' ').toUpperCase(),
                style: const TextStyle(color: Colors.white70, fontSize: 13))),
              Text('${s['count']}', style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w700, color: color)),
            ]),
          );
        }),
      ]),
    );
  }

  List<PieChartSectionData> _pieData(List data) {
    final total = data.fold<double>(0, (sum, s) => sum + (double.tryParse(s['count'].toString()) ?? 0));
    return data.map((s) {
      final count = double.tryParse(s['count'].toString()) ?? 0;
      return PieChartSectionData(
        value: count,
        color: _statusColor(s['status']),
        title: '${(count / total * 100).toStringAsFixed(0)}%',
        titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
        radius: 60,
      );
    }).toList();
  }

  Widget _legendItem(Map s) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: _statusColor(s['status']), shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Expanded(child: Text(s['status'].toString().replaceAll('_', ' '),
        style: const TextStyle(color: Colors.white60, fontSize: 11))),
      Text('${s['count']}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );

  Color _statusColor(String? status) {
    switch (status) {
      case 'pending':          return const Color(0xFFFFA726);
      case 'confirmed':        return const Color(0xFF42A5F5);
      case 'out_for_delivery': return const Color(0xFFAB47BC);
      case 'delivered':        return const Color(0xFF66BB6A);
      case 'cancelled':        return const Color(0xFFEF5350);
      default:                 return Colors.grey;
    }
  }

  Widget _metricCard(String label, String value, IconData icon, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
        Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
      ]),
    ),
  );
}
