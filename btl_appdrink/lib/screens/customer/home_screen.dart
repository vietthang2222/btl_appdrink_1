import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../../providers/providers.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';
import '../../data/sample_data.dart';
import 'drink_detail_screen.dart';
import 'cart_screen.dart';
import 'order_tracking_screen.dart';
import 'profile_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});
  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeTab(),
    const SearchTab(),
    const OrdersTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade100)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(Icons.home_rounded, 'Trang chủ', 0),
                _navItem(Icons.search_rounded, 'Tìm kiếm', 1),
                GestureDetector(
                  onTap: () {
                    if (cart.itemCount > 0) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
                    }
                  },
                  child: badges.Badge(
                    showBadge: cart.itemCount > 0,
                    badgeContent: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                    badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.accent),
                    child: const Icon(Icons.shopping_bag_rounded, size: 26, color: AppColors.textMuted),
                  ),
                ),
                _navItem(Icons.receipt_long_rounded, 'Đơn hàng', 2),
                _navItem(Icons.person_rounded, 'Hồ sơ', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 26, color: selected ? AppColors.primary : AppColors.textMuted),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: selected ? AppColors.primary : AppColors.textMuted, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
      ]),
    );
  }
}

// =================== HOME TAB ===================
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    final auth = context.watch<AuthProvider>();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHero(context, auth.user?.name ?? 'Bạn')),
        SliverToBoxAdapter(child: _buildCategories(context, menu)),
        SliverToBoxAdapter(child: _buildBestSellers(context, menu)),
        SliverToBoxAdapter(child: _buildAllDrinks(context, menu)),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  Widget _buildHero(BuildContext context, String name) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Xin chào, $name ☀️', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                Text('Hôm nay uống gì?', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text('Q.1, HCM', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: TextField(
                onChanged: context.read<MenuProvider>().setSearch,
                decoration: InputDecoration(
                  hintText: 'Tìm cà phê, trà sữa...',
                  hintStyle: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  filled: false,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context, MenuProvider menu) {
    final categories = ['Tất cả', 'Cà phê', 'Trà sữa', 'Matcha', 'Nước ép'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionHeader(title: 'Danh mục'),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = categories[i];
              return CategoryChip(
                label: cat,
                isSelected: menu.selectedCategory == cat,
                onTap: () => menu.setCategory(cat),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _buildBestSellers(BuildContext context, MenuProvider menu) {
    final best = menu.bestSellers;
    if (best.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionHeader(title: '🔥 Bán chạy nhất'),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: best.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) => SizedBox(
              width: 150,
              child: DrinkCard(
                drink: best[i],
                onTap: () => _goDetail(ctx, best[i]),
                onAddToCart: () => _goDetail(ctx, best[i]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildAllDrinks(BuildContext context, MenuProvider menu) {
    final drinks = menu.filteredDrinks;
    if (drinks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: EmptyState(emoji: '🔍', title: 'Không tìm thấy', subtitle: 'Thử tìm với từ khóa khác'),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionHeader(title: 'Thực đơn (${drinks.length})'),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75,
          ),
          itemCount: drinks.length,
          itemBuilder: (ctx, i) => DrinkCard(
            drink: drinks[i],
            onTap: () => _goDetail(ctx, drinks[i]),
            onAddToCart: () => _goDetail(ctx, drinks[i]),
          ),
        ),
      ]),
    );
  }

  void _goDetail(BuildContext context, DrinkModel drink) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DrinkDetailScreen(drink: drink)));
  }
}

// =================== SEARCH TAB ===================
class SearchTab extends StatefulWidget {
  const SearchTab({super.key});
  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _ctrl = TextEditingController();
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<MenuProvider>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            controller: _ctrl, autofocus: false,
            onChanged: menu.setSearch,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm đồ uống...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _ctrl.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _ctrl.clear(); menu.setSearch(''); }) : null,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: menu.filteredDrinks.isEmpty
                ? const EmptyState(emoji: '🔍', title: 'Không tìm thấy', subtitle: 'Thử từ khóa khác nhé')
                : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75),
              itemCount: menu.filteredDrinks.length,
              itemBuilder: (ctx, i) {
                final d = menu.filteredDrinks[i];
                return DrinkCard(drink: d, onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => DrinkDetailScreen(drink: d))), onAddToCart: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => DrinkDetailScreen(drink: d))));
              },
            ),
          ),
        ]),
      ),
    );
  }
}

// =================== ORDERS TAB ===================
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();
    return Scaffold(
      appBar: AppBar(title: Text('Đơn hàng của tôi', style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: AppColors.textDark)), backgroundColor: Colors.white, elevation: 0),
      body: orders.orders.isEmpty
          ? const EmptyState(emoji: '📦', title: 'Chưa có đơn hàng', subtitle: 'Hãy đặt ngay ly đồ uống yêu thích đầu tiên!')
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) => _OrderCard(order: orders.orders[i]),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(order.id, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primary)),
            OrderStatusBadge(status: order.status),
          ]),
          const SizedBox(height: 8),
          Text(order.address, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text(formatPrice(order.total), style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
        ]),
      ),
    );
  }
}
