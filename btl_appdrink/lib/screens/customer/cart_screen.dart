import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/providers.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _voucherCtrl = TextEditingController();
  final _addressCtrl = TextEditingController(text: '12 Hai Bà Trưng, Quận 1');
  String _note = '';

  @override
  void dispose() { _voucherCtrl.dispose(); _addressCtrl.dispose(); super.dispose(); }

  void _applyVoucher() {
    final ok = context.read<CartProvider>().applyVoucher(_voucherCtrl.text);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? '🎉 Áp dụng voucher thành công!' : '❌ Mã không hợp lệ hoặc chưa đủ điều kiện'),
      backgroundColor: ok ? AppColors.success : Colors.red,
    ));
  }

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();
    final auth = context.read<AuthProvider>();
    if (cart.items.isEmpty) return;
    if (_addressCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập địa chỉ giao hàng')));
      return;
    }
    orders.placeOrder(
      items: List.from(cart.items),
      address: _addressCtrl.text,
      customerName: auth.user?.name ?? 'Khách',
      customerPhone: auth.user?.phone ?? '09xxxxxxxx',
      subtotal: cart.subtotal,
      shippingFee: cart.shippingFee,
      discount: cart.discount,
      paymentMethod: cart.paymentMethod,
      voucherCode: cart.appliedVoucher?.code,
    );
    cart.clearCart();
    if (!mounted) return;
    Navigator.pop(context);
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('✅', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text('Đặt hàng thành công!', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark)),
        const SizedBox(height: 8),
        Text('Đơn hàng của bạn đang được xử lý.\nDự kiến giao trong 20–30 phút.', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted), textAlign: TextAlign.center),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK', style: TextStyle(color: AppColors.primary)))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Giỏ hàng (${cart.itemCount})', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.textDark, fontSize: 17)),
        backgroundColor: Colors.white, elevation: 0, foregroundColor: AppColors.textDark,
        actions: [if (cart.items.isNotEmpty) TextButton(onPressed: () { cart.clearCart(); Navigator.pop(context); }, child: const Text('Xóa tất cả', style: TextStyle(color: Colors.red, fontSize: 13)))],
      ),
      body: cart.items.isEmpty
          ? const EmptyState(emoji: '🛒', title: 'Giỏ hàng trống', subtitle: 'Hãy thêm đồ uống yêu thích vào giỏ!')
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Items
          ...cart.items.map((item) => _CartItemTile(item: item)),
          const SizedBox(height: 16),

          // Address
          _SectionCard(
            title: '📍 Địa chỉ giao hàng',
            child: TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(hintText: 'Nhập địa chỉ nhận hàng', border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero),
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),
          const SizedBox(height: 12),

          // Voucher
          _SectionCard(
            title: '🎟 Voucher giảm giá',
            child: cart.appliedVoucher != null
                ? Row(children: [
              Expanded(child: Text(cart.appliedVoucher!.description, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.success))),
              TextButton(onPressed: cart.removeVoucher, child: const Text('Xóa', style: TextStyle(color: Colors.red, fontSize: 12))),
            ])
                : Row(children: [
              Expanded(child: TextField(controller: _voucherCtrl, decoration: const InputDecoration(hintText: 'Nhập mã voucher (VD: BEAN20)', border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero), style: GoogleFonts.poppins(fontSize: 14))),
              ElevatedButton(onPressed: _applyVoucher, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), textStyle: const TextStyle(fontSize: 12)), child: const Text('Áp dụng')),
            ]),
          ),
          const SizedBox(height: 12),

          // Payment method
          _SectionCard(
            title: '💳 Phương thức thanh toán',
            child: Column(
              children: [
                _PayTile(id: 'COD', label: 'Tiền mặt khi nhận', icon: '💵', cart: cart),
                _PayTile(id: 'MoMo', label: 'Ví MoMo', icon: '💜', cart: cart),
                _PayTile(id: 'ZaloPay', label: 'ZaloPay', icon: '💙', cart: cart),
                _PayTile(id: 'VNPay', label: 'VNPay', icon: '🔴', cart: cart),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Summary
          _SectionCard(
            title: '📋 Chi tiết đơn hàng',
            child: Column(children: [
              _SumRow('Tạm tính', formatPrice(cart.subtotal)),
              _SumRow('Phí vận chuyển', formatPrice(cart.shippingFee)),
              if (cart.discount > 0) _SumRow('Giảm giá', '-${formatPrice(cart.discount)}', isDiscount: true),
              const Divider(height: 20),
              _SumRow('Tổng cộng', formatPrice(cart.total), isTotal: true),
            ]),
          ),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: cart.items.isNotEmpty ? Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: _placeOrder,
          child: Text('Đặt hàng · ${formatPrice(cart.total)}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ) : null,
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final item;
  const _CartItemTile({required this.item});
  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade100)),
      child: Row(children: [
        Text(item.drink.emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.drink.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(item.customizationText, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
          Text(formatPrice(item.totalPrice), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
        ])),
        Column(children: [
          Row(children: [
            GestureDetector(onTap: () => cart.updateQty(item.cartId, item.quantity - 1), child: const _QtyBtn(icon: Icons.remove)),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('${item.quantity}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15))),
            GestureDetector(onTap: () => cart.updateQty(item.cartId, item.quantity + 1), child: const _QtyBtn(icon: Icons.add)),
          ]),
        ]),
      ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  const _QtyBtn({required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    width: 28, height: 28,
    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
    child: Icon(icon, size: 16, color: AppColors.textDark),
  );
}

class _PayTile extends StatelessWidget {
  final String id, label, icon;
  final CartProvider cart;
  const _PayTile({required this.id, required this.label, required this.icon, required this.cart});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => cart.setPaymentMethod(id),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: GoogleFonts.poppins(fontSize: 13))),
        Radio(value: id, groupValue: cart.paymentMethod, onChanged: (_) => cart.setPaymentMethod(id), activeColor: AppColors.primary),
      ]),
    ),
  );
}

class _SumRow extends StatelessWidget {
  final String label, value;
  final bool isTotal, isDiscount;
  const _SumRow(this.label, this.value, {this.isTotal = false, this.isDiscount = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: isTotal ? 15 : 13, color: isTotal ? AppColors.textDark : AppColors.textMuted, fontWeight: isTotal ? FontWeight.w700 : FontWeight.normal)),
      Text(value, style: GoogleFonts.poppins(fontSize: isTotal ? 15 : 13, color: isDiscount ? AppColors.success : (isTotal ? AppColors.primary : AppColors.textDark), fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500)),
    ]),
  );
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade100)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
      const SizedBox(height: 10),
      child,
    ]),
  );
}