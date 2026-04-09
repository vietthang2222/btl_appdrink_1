import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'utils/app_theme.dart';
import 'providers/cart_provider.dart';
import 'providers/providers.dart';
import 'screens/customer/auth_screen.dart';
import 'screens/customer/home_screen.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/shipper/shipper_screen.dart';
import 'firebase_options.dart'; // ✅ thêm dòng này


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // ✅ sửa dòng này
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const TheBeanApp(),
    ),
  );
}

class TheBeanApp extends StatelessWidget {
  const TheBeanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Bean',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const RootScreen(),
    );
  }
}

// Root: decides what to show based on auth state
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isLoggedIn) return const RoleSelectorScreen();
    return const CustomerMainScreen();
  }
}

// =================== ROLE SELECTOR ===================
class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                // Logo
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(28)),
                  child: const Center(child: Text('☕', style: TextStyle(fontSize: 52))),
                ),
                const SizedBox(height: 20),
                Text('The Bean', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                Text('Coffee & Tea Delivery', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 8),
                Text('Đặt ngay, nhận ngay!', style: GoogleFonts.poppins(color: Colors.white60, fontSize: 14)),
                const SizedBox(height: 48),

                // Role cards
                _RoleCard(
                  emoji: '👤',
                  title: 'Khách hàng',
                  subtitle: 'Đặt đồ uống yêu thích',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                ),
                const SizedBox(height: 14),
                _RoleCard(
                  emoji: '📊',
                  title: 'Quản trị viên',
                  subtitle: 'Quản lý cửa hàng',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMainScreen())),
                ),
                const SizedBox(height: 14),
                _RoleCard(
                  emoji: '🛵',
                  title: 'Người giao hàng',
                  subtitle: 'Nhận và giao đơn hàng',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShipperMainScreen())),
                ),

                const SizedBox(height: 32),
                Text('© 2025 The Bean — Bài tập lớn Flutter', style: GoogleFonts.poppins(color: Colors.white38, fontSize: 11)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final VoidCallback onTap;
  const _RoleCard({required this.emoji, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            Text(subtitle, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
          ])),
          const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
        ]),
      ),
    );
  }
}