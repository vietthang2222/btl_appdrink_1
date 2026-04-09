import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';

class ShipperMainScreen extends StatefulWidget {
  const ShipperMainScreen({super.key});
  @override
  State<ShipperMainScreen> createState() => _ShipperMainScreenState();
}

class _ShipperMainScreenState extends State<ShipperMainScreen> {
  bool _isOnline = true;
  bool _pickedUp = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(children: [
        // Header
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF283593)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(children: [
                Row(children: [
                  const CircleAvatar(backgroundColor: Colors.white24, radius: 24, child: Text('H', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Trần Văn Hùng', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    Row(children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: _isOnline ? const Color(0xFF69F0AE) : Colors.grey)),
                      const SizedBox(width: 6),
                      Text(_isOnline ? 'Đang online' : 'Offline', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                    ]),
                  ])),
                  Switch(
                    value: _isOnline,
                    onChanged: (v) => setState(() => _isOnline = v),
                    activeColor: const Color(0xFF69F0AE),
                  ),
                ]),
                const SizedBox(height: 16),

                // Earnings banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Thu nhập hôm nay', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11)),
                      Text('285.000đ', style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                    ])),
                    const SizedBox(width: 16),
                    Container(width: 1, height: 40, color: Colors.white24),
                    const SizedBox(width: 16),
                    Column(children: [
                      Text('Mục tiêu', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11)),
                      Text('500.000đ', style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 80,
                        child: LinearProgressIndicator(value: 0.57, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Color(0xFF69F0AE)), minHeight: 6, borderRadius: BorderRadius.circular(3)),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),

        // Stats
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _ShipStat(value: '12', label: 'Đơn hôm nay', icon: '📦'),
            const SizedBox(width: 10),
            _ShipStat(value: '4.9', label: 'Đánh giá', icon: '⭐'),
            const SizedBox(width: 10),
            _ShipStat(value: '23km', label: 'Quãng đường', icon: '🛵'),
          ]),
        ),

        // Active task
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Đơn đang thực hiện', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),

            // Pick up card
            _TaskCard(
              type: 'Đến lấy hàng',
              typeColor: const Color(0xFFE65100),
              typeBg: const Color(0xFFFFF3E0),
              icon: '🏪',
              title: 'The Bean Coffee',
              subtitle: '45 Lý Thường Kiệt, Q.10',
              distance: '0.8km',
              note: '🧋 Trà sữa Oolong L × 2  ·  ☕ Bạc xỉu M × 1',
              isDone: _pickedUp,
              onNavigate: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đang mở Google Maps...'))),
              onConfirm: () {
                setState(() => _pickedUp = true);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Đã xác nhận lấy hàng!'), backgroundColor: AppColors.success));
              },
              confirmLabel: 'Đã lấy hàng',
            ),
            const SizedBox(height: 12),

            _TaskCard(
              type: 'Giao đến khách',
              typeColor: const Color(0xFF1A237E),
              typeBg: const Color(0xFFE8EAF6),
              icon: '📍',
              title: 'Nguyễn Thị Lan',
              subtitle: '12 Hai Bà Trưng, Quận 1',
              distance: '1.2km · SĐT: 090 xxx xxxx',
              note: '💰 COD: 95.000đ  ·  Ghi chú: Ít đá, ít đường',
              isDone: false,
              onNavigate: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đang mở Google Maps...'))),
              onConfirm: () {
                showDialog(context: context, builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Text('Xác nhận giao hàng'),
                  content: const Text('Bạn đã giao hàng thành công cho khách?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                    ElevatedButton(onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Giao hàng thành công! +15.000đ'), backgroundColor: AppColors.success));
                    }, child: const Text('Xác nhận')),
                  ],
                ));
              },
              confirmLabel: 'Đã giao xong',
            ),
          ]),
        ),

        // History
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Đơn hàng hôm nay', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...[
              ['☕', 'Bạc xỉu × 2', '12 Hai Bà Trưng', '+18.000đ', '14:22'],
              ['🧋', 'Trà sữa Oolong × 1', '45 Nguyễn Du', '+12.000đ', '13:45'],
              ['🍵', 'Matcha × 2', '88 Lê Lợi', '+22.000đ', '12:10'],
              ['☕', 'Cà phê sữa đá × 3', '23 Đồng Khởi', '+20.000đ', '11:30'],
            ].map((h) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
              child: Row(children: [
                Text(h[0], style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(h[1], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
                  Text(h[2], style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(h[3], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.success)),
                  Text(h[4], style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
                ]),
              ]),
            )),
          ]),
        ),
      ]),
    );
  }
}

class _ShipStat extends StatelessWidget {
  final String value, label, icon;
  const _ShipStat({required this.value, required this.label, required this.icon});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade100)),
      child: Column(children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1A237E))),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted), textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _TaskCard extends StatelessWidget {
  final String type, title, subtitle, distance, note, confirmLabel;
  final Color typeColor, typeBg;
  final String icon;
  final bool isDone;
  final VoidCallback onNavigate, onConfirm;

  const _TaskCard({required this.type, required this.title, required this.subtitle, required this.distance, required this.note, required this.confirmLabel, required this.typeColor, required this.typeBg, required this.icon, required this.isDone, required this.onNavigate, required this.onConfirm});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: isDone ? AppColors.success.withOpacity(0.3) : Colors.grey.shade100),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: isDone ? AppColors.success.withOpacity(0.1) : typeBg, borderRadius: BorderRadius.circular(10)),
          child: Text(isDone ? '✅ Hoàn thành' : type, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: isDone ? AppColors.success : typeColor)),
        ),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
          Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
          Text(distance, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
        ])),
      ]),
      Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
        child: Text(note, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
      ),
      if (!isDone) Row(children: [
        Expanded(child: OutlinedButton.icon(
          onPressed: onNavigate,
          icon: const Icon(Icons.map_outlined, size: 16),
          label: const Text('Chỉ đường', style: TextStyle(fontSize: 13)),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        )),
        const SizedBox(width: 8),
        Expanded(child: ElevatedButton.icon(
          onPressed: onConfirm,
          icon: const Icon(Icons.check_rounded, size: 16),
          label: Text(confirmLabel, style: const TextStyle(fontSize: 13)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        )),
      ]),
    ]),
  );
}