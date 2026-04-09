// order_tracking_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderModel order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = ['Xác nhận', 'Đang pha', 'Đang giao', 'Đã nhận'];
    final stepIcons = ['✅', '☕', '🛵', '🏠'];
    final current = order.statusStep.clamp(0, 3);

    return Scaffold(
      appBar: AppBar(
        title: Text('Theo dõi đơn ${order.id}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
        backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark,
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Status header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: AppColors.heroGradient, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            Text(stepIcons[current.clamp(0, 3)], style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(order.statusText, style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            if (order.status == OrderStatus.delivering)
              Padding(padding: const EdgeInsets.only(top: 4), child: Text('Dự kiến đến lúc ${_eta()}', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13))),
          ]),
        ),
        const SizedBox(height: 20),

        // Stepper
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
          child: Column(
            children: List.generate(steps.length, (i) {
              final done = i <= current;
              final active = i == current;
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? (active ? AppColors.accent : AppColors.primary) : Colors.grey.shade100,
                    ),
                    child: Center(child: Text(done ? (active ? stepIcons[i] : '✓') : '${i + 1}', style: TextStyle(color: done ? Colors.white : Colors.grey, fontSize: active ? 14 : 13, fontWeight: FontWeight.bold))),
                  ),
                  if (i < steps.length - 1) Container(width: 2, height: 36, color: i < current ? AppColors.primary : Colors.grey.shade200),
                ]),
                const SizedBox(width: 14),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(steps[i], style: GoogleFonts.poppins(fontSize: 14, fontWeight: active ? FontWeight.w700 : FontWeight.normal, color: done ? AppColors.textDark : AppColors.textMuted)),
                ),
              ]);
            }),
          ),
        ),
        const SizedBox(height: 16),

        // Map mock
        if (order.status == OrderStatus.delivering) ...[
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Stack(children: [
              // Grid lines
              for (final y in [0.33, 0.66]) Positioned(top: 160 * y, left: 0, right: 0, child: Container(height: 2, color: Colors.white.withOpacity(0.5))),
              for (final x in [0.25, 0.5, 0.75]) Positioned(left: MediaQuery.of(context).size.width * x - 32, top: 0, bottom: 0, child: Container(width: 2, color: Colors.white.withOpacity(0.5))),
              const Positioned(left: 24, top: 20, child: Text('🏪', style: TextStyle(fontSize: 24))),
              const Positioned(left: 100, top: 70, child: Text('🛵', style: TextStyle(fontSize: 28))),
              const Positioned(right: 24, bottom: 20, child: Text('📍', style: TextStyle(fontSize: 28))),
              Center(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(10)),
                child: Text('Shipper cách bạn ~1.2km', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.success, fontWeight: FontWeight.w600)),
              )),
            ]),
          ),
          const SizedBox(height: 16),
        ],

        // Order details
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Chi tiết đơn hàng', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            _DetailRow(icon: Icons.location_on_outlined, text: order.address),
            _DetailRow(icon: Icons.payment_outlined, text: order.paymentMethod),
            if (order.shipperName != null) _DetailRow(icon: Icons.delivery_dining, text: 'Shipper: ${order.shipperName} · ${order.shipperPhone}'),
            const Divider(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Tổng tiền', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
              Text(formatPrice(order.total), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
            ]),
          ]),
        ),
      ]),
    );
  }

  String _eta() {
    final t = DateTime.now().add(const Duration(minutes: 15));
    return '${t.hour}:${t.minute.toString().padLeft(2, '0')}';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DetailRow({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Icon(icon, size: 16, color: AppColors.textMuted),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted))),
    ]),
  );
}