import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../models/models.dart';

// =================== DRINK CARD ===================
class DrinkCard extends StatelessWidget {
  final DrinkModel drink;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const DrinkCard({super.key, required this.drink, required this.onTap, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            Container(
              height: 110,
              decoration: BoxDecoration(
                color: _bgColor(drink.category),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Stack(
                children: [
                  Center(child: Text(drink.emoji, style: const TextStyle(fontSize: 50))),
                  if (drink.isBestSeller)
                    Positioned(top: 8, left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                        child: Text('Bán chạy', style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  if (!drink.isAvailable)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Center(child: Text('Hết hàng', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600))),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(drink.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    const Icon(Icons.star_rounded, color: AppColors.gold, size: 13),
                    const SizedBox(width: 2),
                    Text('${drink.rating} (${drink.reviewCount})', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted)),
                  ]),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatPrice(drink.basePrice), style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
                      GestureDetector(
                        onTap: drink.isAvailable ? onAddToCart : null,
                        child: Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                            color: drink.isAvailable ? AppColors.primary : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _bgColor(String cat) {
    switch (cat) {
      case 'coffee': return const Color(0xFFFFF3E0);
      case 'tea': return const Color(0xFFF3E5F5);
      case 'matcha': return const Color(0xFFE8F5E9);
      case 'juice': return const Color(0xFFFFF8E1);
      default: return const Color(0xFFF5F5F5);
    }
  }
}

// =================== PRICE FORMATTER ===================
String formatPrice(double price) {
  return '${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ';
}

// =================== SECTION HEADER ===================
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.actionText, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
        if (actionText != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionText!, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}

// =================== CATEGORY CHIP ===================
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({super.key, required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade200),
        ),
        child: Text(label, style: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textMuted,
        )),
      ),
    );
  }
}

// =================== ORDER STATUS BADGE ===================
class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;
  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (status) {
      case OrderStatus.pending: bg = const Color(0xFFE3F2FD); fg = const Color(0xFF1565C0); break;
      case OrderStatus.confirmed: bg = const Color(0xFFF3E5F5); fg = const Color(0xFF6A1B9A); break;
      case OrderStatus.preparing: bg = const Color(0xFFFFF3E0); fg = const Color(0xFFE65100); break;
      case OrderStatus.delivering: bg = const Color(0xFFE8EAF6); fg = const Color(0xFF1A237E); break;
      case OrderStatus.delivered: bg = const Color(0xFFE8F5E9); fg = const Color(0xFF2E7D32); break;
      case OrderStatus.cancelled: bg = const Color(0xFFFFEBEE); fg = const Color(0xFFC62828); break;
    }
    final order = OrderModel(id:'', items:[], address:'', customerName:'', customerPhone:'', subtotal:0, paymentMethod:'', createdAt: DateTime.now(), status: status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(order.statusText, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// =================== LOADING INDICATOR ===================
class AppLoader extends StatelessWidget {
  const AppLoader({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2.5),
    );
  }
}

// =================== EMPTY STATE ===================
class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyState({super.key, required this.emoji, required this.title, required this.subtitle, this.buttonText, this.onButton});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textMuted), textAlign: TextAlign.center),
            if (buttonText != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(onPressed: onButton, child: Text(buttonText!)),
            ],
          ],
        ),
      ),
    );
  }
}