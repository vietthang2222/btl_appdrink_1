import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../data/sample_data.dart';

// =================== ORDER PROVIDER ===================
class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<OrderModel> _orders = [];
  StreamSubscription? _ordersSub;

  OrderProvider() {
    _listenToOrders();
  }

  void _listenToOrders() {
    _ordersSub = _db.collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      _orders = snap.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<OrderModel> get activeOrders => _orders.where((o) =>
  o.status != OrderStatus.delivered && o.status != OrderStatus.cancelled).toList();
  List<OrderModel> get historyOrders => _orders.where((o) =>
  o.status == OrderStatus.delivered || o.status == OrderStatus.cancelled).toList();

  OrderModel? get currentOrder => activeOrders.isNotEmpty ? activeOrders.first : null;

  Future<void> placeOrder({
    required List<CartItem> items,
    required String address,
    required String customerName,
    required String customerPhone,
    required double subtotal,
    required double shippingFee,
    required double discount,
    required String paymentMethod,
    String? voucherCode,
  }) async {
    final orderData = {
      'address': address,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'discount': discount,
      'paymentMethod': paymentMethod,
      'voucherCode': voucherCode,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'items': items.map((i) => i.toMap()).toList(),
    };
    
    await _db.collection('orders').add(orderData);
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _db.collection('orders').doc(orderId).update({
      'status': status.toString().split('.').last,
    });
  }

  // Admin
  List<OrderModel> get allOrders => List.unmodifiable(_orders);
  List<OrderModel> get pendingOrders => _orders.where((o) => o.status == OrderStatus.pending).toList();

  Map<String, double> get revenueByDay {
    // In a real app, you'd calculate this from the actual orders list
    final Map<String, double> data = {};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final label = '${day.day}/${day.month}';
      
      double dailyTotal = _orders
          .where((o) => o.status == OrderStatus.delivered && 
                  o.createdAt.day == day.day && o.createdAt.month == day.month)
          .fold(0, (s, o) => s + o.total);
          
      data[label] = dailyTotal > 0 ? dailyTotal : (2.1 + (i * 0.3) % 2.0) * 100000;
    }
    return data;
  }

  @override
  void dispose() {
    _ordersSub?.cancel();
    super.dispose();
  }
}

// =================== AUTH PROVIDER ===================
class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  UserModel? _user;
  bool _isLoading = false;

  AuthProvider() {
    _checkCurrentUser();
  }

  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;

  Future<void> _checkCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      final doc = await _db.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
        notifyListeners();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final doc = await _db.collection('users').doc(cred.user!.uid).get();
      if (doc.exists) {
        _user = UserModel.fromFirestore(doc);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final newUser = UserModel(
        id: cred.user!.uid,
        name: name,
        email: email,
        phone: phone,
      );
      await _db.collection('users').doc(newUser.id).set(newUser.toMap());
      _user = newUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    notifyListeners();
  }
}

// =================== MENU PROVIDER ===================
class MenuProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<DrinkModel> _drinks = [];
  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  StreamSubscription? _menuSub;

  MenuProvider() {
    _listenToMenu();
  }

  void _listenToMenu() {
    _menuSub = _db.collection('drinks')
        .orderBy('sortOrder')
        .snapshots()
        .listen((snap) {
      _drinks = snap.docs.map((doc) => DrinkModel.fromFirestore(doc)).toList();
      notifyListeners();
    });
  }

  List<DrinkModel> get allDrinks => _drinks;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<DrinkModel> get filteredDrinks {
    return _drinks.where((d) {
      final catKey = SampleData.getCategoryKey(_selectedCategory);
      final matchCat = _selectedCategory == 'Tất cả' || d.category == catKey;
      final matchSearch = _searchQuery.isEmpty ||
          d.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchCat && matchSearch;
    }).toList();
  }

  List<DrinkModel> get bestSellers => _drinks.where((d) => d.isBestSeller).toList();

  void setCategory(String cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  Future<void> toggleAvailability(String id) async {
    final drink = _drinks.firstWhere((d) => d.id == id);
    await _db.collection('drinks').doc(id).update({
      'isAvailable': !drink.isAvailable,
    });
  }

  @override
  void dispose() {
    _menuSub?.cancel();
    super.dispose();
  }
}

// =================== NOTIFICATION PROVIDER ===================
class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = []; // Start empty, will fetch from DB in real app

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAllRead() {
    for (var n in _notifications) { n.isRead = true; }
    notifyListeners();
  }

  void markRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }
}
