// =================== DRINK DETAIL SCREEN ===================
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';
import '../../data/sample_data.dart';

class DrinkDetailScreen extends StatefulWidget {
  final DrinkModel drink;
  const DrinkDetailScreen({super.key, required this.drink});
  @override
  State<DrinkDetailScreen> createState() => _DrinkDetailScreenState();
}

class _DrinkDetailScreenState extends State<DrinkDetailScreen> {
  String _size = 'M';
  String _sugar = '50%';
  String _ice = 'Bình thường';
  final Set<String> _toppings = {};
  int _qty = 1;

  double get _price {
    double base = widget.drink.basePrice;
    if (_size == 'S') base -= 10000;
    if (_size == 'L') base += 10000;
    double top = _toppings.length * 10000;
    return (base + top) * _qty;
  }

  void _addToCart() {
    final toppings = widget.drink.toppings.where((t) => _toppings.contains(t.id)).toList();
    context.read<CartProvider>().addItem(widget.drink, _size, _sugar, _ice, toppings);
    // Add qty times
    for (int i = 1; i < _qty; i++) {
      context.read<CartProvider>().addItem(widget.drink, _size, _sugar, _ice, toppings);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Đã thêm ${widget.drink.name} vào giỏ hàng!'),
      backgroundColor: AppColors.success,
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final drink = widget.drink;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  color: _catColor(drink.category),
                ),
                child: Center(child: Text(drink.emoji, style: const TextStyle(fontSize: 100))),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Header
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(drink.name, style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star_rounded, color: AppColors.gold, size: 16),
                      const SizedBox(width: 4),
                      Text('${drink.rating} · ${drink.reviewCount} đánh giá', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted)),
                    ]),
                  ])),
                  Text('từ ${formatPrice(drink.basePrice)}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ]),
                const SizedBox(height: 12),
                Text(drink.description, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textMuted, height: 1.6)),
                const SizedBox(height: 24),

                // Size
                _optionSection('Chọn size', ['S', 'M', 'L'], _size, (v) => setState(() => _size = v),
                  extras: {'S': '-10.000đ', 'M': '', 'L': '+10.000đ'},
                ),
                const SizedBox(height: 20),

                // Sugar
                _optionSection('Mức đường', drink.sugarOptions, _sugar, (v) => setState(() => _sugar = v)),
                const SizedBox(height: 20),

                // Ice
                _optionSection('Mức đá', drink.iceOptions, _ice, (v) => setState(() => _ice = v)),

                // Toppings
                if (drink.toppings.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('Topping (+10.000đ/loại)', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: drink.toppings.map((t) {
                      final sel = _toppings.contains(t.id);
                      return GestureDetector(
                        onTap: () => setState(() => sel ? _toppings.remove(t.id) : _toppings.add(t.id)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: sel ? AppColors.primary : Colors.grey.shade200),
                          ),
                          child: Text(t.name, style: GoogleFonts.poppins(fontSize: 12, color: sel ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.w500)),
                        ),
                      );
                    }).toList(),
                  ),
                ],

                // Reviews
                const SizedBox(height: 24),
                const SectionHeader(title: 'Đánh giá'),
                const SizedBox(height: 12),
                ...SampleData.sampleReviews.where((r) => r.drinkId == drink.id).map((r) => _ReviewTile(review: r)),
                if (SampleData.sampleReviews.where((r) => r.drinkId == drink.id).isEmpty)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text('Chưa có đánh giá', style: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 13))),

                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        color: Colors.white,
        child: Row(children: [
          // Quantity
          Container(
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.remove, size: 18), onPressed: () { if (_qty > 1) setState(() => _qty--); }),
              Text('$_qty', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
              IconButton(icon: const Icon(Icons.add, size: 18), onPressed: () => setState(() => _qty++)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: drink.isAvailable ? _addToCart : null,
              child: Text('Thêm vào giỏ · ${formatPrice(_price)}'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _optionSection(String label, List<String> options, String selected, Function(String) onSelect, {Map<String, String>? extras}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8, runSpacing: 8,
        children: options.map((o) {
          final sel = selected == o;
          return GestureDetector(
            onTap: () => onSelect(o),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: sel ? AppColors.primary : Colors.grey.shade200),
              ),
              child: Column(children: [
                Text(o, style: GoogleFonts.poppins(fontSize: 13, color: sel ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.w500)),
                if (extras != null && extras[o] != null && extras[o]!.isNotEmpty)
                  Text(extras[o]!, style: GoogleFonts.poppins(fontSize: 10, color: sel ? Colors.white70 : AppColors.textMuted)),
              ]),
            ),
          );
        }).toList(),
      ),
    ]);
  }

  Color _catColor(String cat) {
    switch (cat) {
      case 'coffee': return const Color(0xFFFFF3E0);
      case 'tea': return const Color(0xFFF3E5F5);
      case 'matcha': return const Color(0xFFE8F5E9);
      case 'juice': return const Color(0xFFFFF8E1);
      default: return const Color(0xFFF5F5F5);
    }
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _ReviewTile({required this.review});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(backgroundColor: AppColors.primary, radius: 16, child: Text(review.userName.isNotEmpty ? review.userName[0] : 'U', style: const TextStyle(color: Colors.white, fontSize: 13))),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(review.userName, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
            Row(children: List.generate(5, (i) => Icon(Icons.star_rounded, size: 12, color: i < review.rating ? AppColors.gold : Colors.grey.shade300))),
          ])),
          Text('${review.createdAt.day}/${review.createdAt.month}', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
        ]),
        const SizedBox(height: 8),
        Text(review.comment, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted)),
      ]),
    );
  }
}
