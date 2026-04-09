import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/providers.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});
  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _tab = 0;
  final List<String> _tabs = ['Dashboard', 'Đơn hàng', 'Thực đơn', 'Khuyến mãi'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('The Bean — Quản trị', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
          const Padding(padding: EdgeInsets.only(right: 8), child: CircleAvatar(backgroundColor: Colors.white24, radius: 16, child: Text('A', style: TextStyle(color: Colors.white, fontSize: 13)))),
        ],
      ),
      body: Column(children: [
        // Tab bar
        Container(
          color: Colors.white,
          child: Row(
            children: List.generate(_tabs.length, (i) => Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _tab == i ? AppColors.primary : Colors.transparent, width: 2))),
                  child: Text(_tabs[i], textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 13, fontWeight: _tab == i ? FontWeight.w600 : FontWeight.normal, color: _tab == i ? AppColors.primary : AppColors.textMuted)),
                ),
              ),
            )),
          ),
        ),

        Expanded(child: [
          const _DashboardTab(),
          const _OrdersAdminTab(),
          const _MenuAdminTab(),
          const _PromotionsTab(),
        ][_tab]),
      ]),
    );
  }
}

// =================== DASHBOARD TAB ===================
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();
    return ListView(padding: const EdgeInsets.all(16), children: [
      // Stats
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
        children: [
          _StatCard(label: 'Doanh thu hôm nay', value: '3.2M đ', trend: '↑ 12%', color: AppColors.primary),
          _StatCard(label: 'Đơn hàng', value: '47', trend: '↑ 8 đơn', color: AppColors.accent),
          _StatCard(label: 'Chờ xử lý', value: '${orders.pendingOrders.length + 5}', trend: '⚡ Ngay', color: AppColors.warning, isAlert: true),
          _StatCard(label: 'Đánh giá TB', value: '4.8 ⭐', trend: '128 đánh giá', color: AppColors.gold),
        ],
      ),
      const SizedBox(height: 20),

      Text('Doanh thu 7 ngày', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Container(
        height: 220,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
        child: BarChart(
          BarChartData(
            barGroups: _barGroups(),
            gridData: FlGridData(show: true, horizontalInterval: 1, getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.shade100, strokeWidth: 1)),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) {
                const days = ['T2','T3','T4','T5','T6','T7','CN'];
                return Text(days[v.toInt()], style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted));
              })),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: (v, _) => Text('${v.toInt()}M', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted)))),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            barTouchData: BarTouchData(touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: AppColors.primary,
              getTooltipItem: (g, _, r, __) => BarTooltipItem('${r.toY.toStringAsFixed(1)}M', GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
            )),
          ),
        ),
      ),
      const SizedBox(height: 20),

      // Top drinks
      Text('Món bán chạy hôm nay', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      ...[
        ['☕ Bạc xỉu', '87 ly', '3.393.000đ'],
        ['🧋 Trà sữa Oolong', '64 ly', '2.880.000đ'],
        ['🍵 Matcha latte', '41 ly', '1.968.000đ'],
      ].asMap().entries.map((e) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
        child: Row(children: [
          Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle), child: Center(child: Text('${e.key + 1}', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 12)))),
          const SizedBox(width: 12),
          Expanded(child: Text(e.value[0], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500))),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(e.value[1], style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
            Text(e.value[2], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ]),
        ]),
      )),
    ]);
  }

  List<BarChartGroupData> _barGroups() {
    final vals = [2.1, 2.8, 1.9, 3.4, 2.6, 3.8, 3.2];
    return List.generate(vals.length, (i) => BarChartGroupData(x: i, barRods: [
      BarChartRodData(toY: vals[i], color: i == 6 ? AppColors.primary : AppColors.primary.withOpacity(0.5), width: 22, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
    ]));
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, trend;
  final Color color;
  final bool isAlert;
  const _StatCard({required this.label, required this.value, required this.trend, required this.color, this.isAlert = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: isAlert ? const Color(0xFFFFF3E0) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: isAlert ? AppColors.warning.withOpacity(0.3) : Colors.grey.shade100),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
      const Spacer(),
      Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      Text(trend, style: GoogleFonts.poppins(fontSize: 11, color: isAlert ? AppColors.warning : AppColors.success)),
    ]),
  );
}

// =================== ORDERS ADMIN TAB ===================
class _OrdersAdminTab extends StatelessWidget {
  const _OrdersAdminTab();

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final orders = orderProvider.allOrders;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        _FilterChip(label: 'Tất cả', count: orders.length),
        const SizedBox(width: 8),
        _FilterChip(label: 'Chờ xác nhận', count: orderProvider.pendingOrders.length, color: AppColors.info),
      ]),
      const SizedBox(height: 14),
      ...orders.map((o) => _AdminOrderCard(order: o, onConfirm: () => orderProvider.updateOrderStatus(o.id, OrderStatus.preparing))),
    ]);
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final Color? color;
  const _FilterChip({required this.label, required this.count, this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: (color ?? AppColors.textMuted).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
    child: Text('$label ($count)', style: GoogleFonts.poppins(fontSize: 12, color: color ?? AppColors.textMuted, fontWeight: FontWeight.w500)),
  );
}

class _AdminOrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onConfirm;
  const _AdminOrderCard({required this.order, required this.onConfirm});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade100)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(order.id, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
        const Spacer(),
        OrderStatusBadge(status: order.status),
      ]),
      const SizedBox(height: 6),
      Text(order.address, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
      Text(formatPrice(order.total), style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
      if (order.status == OrderStatus.pending) ...[
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: ElevatedButton(onPressed: onConfirm, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), textStyle: const TextStyle(fontSize: 13)), child: const Text('Xác nhận'))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8), textStyle: const TextStyle(fontSize: 13)), child: const Text('Hủy'))),
        ]),
      ],
    ]),
  );
}

// =================== MENU ADMIN TAB ===================
class _MenuAdminTab extends StatelessWidget {
  const _MenuAdminTab();
  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    return Scaffold(
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: menu.allDrinks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final d = menu.allDrinks[i];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade100)),
            child: Row(children: [
              Text(d.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(formatPrice(d.basePrice), style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
              ])),
              Switch(value: d.isAvailable, onChanged: (_) => menu.toggleAvailability(d.id), activeColor: AppColors.primary),
            ]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Thêm món'),
      ),
    );
  }
}

// =================== PROMOTIONS TAB ===================
class _PromotionsTab extends StatelessWidget {
  const _PromotionsTab();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    ...[
      ['BEAN20', 'Giảm 20%, tối đa 30.000đ', '125 lượt dùng', true],
      ['FREESHIP', 'Miễn phí vận chuyển', '89 lượt dùng', true],
      ['NEWUSER', 'Giảm 50% đơn đầu tiên', '43 lượt dùng', false],
    ].map((v) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (v[3] as bool) ? AppColors.accent.withOpacity(0.3) : Colors.grey.shade100),
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Text('🎟', style: TextStyle(fontSize: 20))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(v[0] as String, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: (v[3] as bool) ? AppColors.success.withOpacity(0.1) : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)), child: Text((v[3] as bool) ? 'Đang chạy' : 'Dừng', style: GoogleFonts.poppins(fontSize: 10, color: (v[3] as bool) ? AppColors.success : AppColors.textMuted))),
          ]),
          Text(v[1] as String, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted)),
          Text(v[2] as String, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
        ])),
        Switch(value: v[3] as bool, onChanged: (_) {}, activeColor: AppColors.primary),
      ]),
    )),
    const SizedBox(height: 12),
    ElevatedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.add),
      label: const Text('Tạo chương trình khuyến mãi'),
      style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(14)),
    ),
  ]);
}