import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final notifs = context.watch<NotificationProvider>();
    final user = auth.user!;
    return ListView(children: [
      // Header
      Container(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Row(children: [
              CircleAvatar(radius: 32, backgroundColor: Colors.white.withOpacity(0.3), child: Text(user.name[0], style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user.name, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                Text(user.email, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                  child: Text('⭐ ${user.loyaltyPoints} điểm thưởng', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                ),
              ])),
            ]),
          ),
        ),
      ),

      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Vouchers
          _MenuSection(title: 'Ưu đãi & Voucher', items: [
            _MenuItem(icon: Icons.local_offer_rounded, label: 'Voucher của tôi', color: const Color(0xFFFF7043), onTap: () => _showVouchers(context)),
            _MenuItem(icon: Icons.stars_rounded, label: 'Điểm thưởng: ${user.loyaltyPoints}đ', color: AppColors.gold, onTap: () {}),
          ]),
          const SizedBox(height: 12),

          // Account
          _MenuSection(title: 'Tài khoản', items: [
            _MenuItem(icon: Icons.person_outline, label: 'Thông tin cá nhân', color: AppColors.primary, onTap: () {}),
            _MenuItem(icon: Icons.location_on_outlined, label: 'Địa chỉ đã lưu', color: AppColors.accent, onTap: () {}),
            _MenuItem(icon: Icons.credit_card_outlined, label: 'Phương thức thanh toán', color: const Color(0xFF5C6BC0), onTap: () {}),
          ]),
          const SizedBox(height: 12),

          // Support
          _MenuSection(title: 'Hỗ trợ', items: [
            _MenuItem(icon: Icons.help_outline, label: 'Câu hỏi thường gặp', color: const Color(0xFF26A69A), onTap: () {}),
            _MenuItem(icon: Icons.chat_bubble_outline, label: 'Liên hệ hỗ trợ', color: AppColors.info, onTap: () {}),
            _MenuItem(icon: Icons.star_outline, label: 'Đánh giá ứng dụng', color: AppColors.gold, onTap: () {}),
          ]),
          const SizedBox(height: 12),

          // Notifications
          _MenuSection(title: 'Thông báo', items: [
            _MenuItem(
              icon: Icons.notifications_outlined,
              label: 'Thông báo (${notifs.unreadCount} chưa đọc)',
              color: Colors.orange,
              onTap: () => _showNotifications(context, notifs),
            ),
          ]),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => auth.logout(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('Đăng xuất', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 20),
          Text('The Bean v1.0.0', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
        ]),
      ),
    ]);
  }

  void _showVouchers(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Voucher của tôi', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...['BEAN20 — Giảm 20%, tối đa 30k', 'FREESHIP — Miễn phí vận chuyển', 'NEWUSER — Giảm 50% đơn đầu'].map((v) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.accent.withOpacity(0.3))),
            child: Row(children: [
              const Text('🎟', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(child: Text(v, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500))),
            ]),
          )),
        ]),
      ),
    );
  }

  void _showNotifications(BuildContext context, NotificationProvider notifs) {
    notifs.markAllRead();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SizedBox(
        height: 400,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Thông báo', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Expanded(child: ListView(children: notifs.notifications.map((n) => ListTile(
              leading: Text(n.type == 'order' ? '📦' : (n.type == 'promo' ? '🎁' : '⭐'), style: const TextStyle(fontSize: 24)),
              title: Text(n.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: Text(n.body, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
              contentPadding: EdgeInsets.zero,
            )).toList())),
          ]),
        ),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _MenuSection({required this.title, required this.items});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 6), child: Text(title, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
      ...items.map((item) => InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: item.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(item.icon, color: item.color, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Text(item.label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right, color: Colors.grey.shade300, size: 20),
          ]),
        ),
      )),
    ]),
  );
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.color, required this.onTap});
}