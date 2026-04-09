import 'package:cloud_firestore/cloud_firestore.dart';

// =================== DRINK MODEL ===================
class DrinkModel {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final String imageUrl;
  final double basePrice;
  final String category;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final bool isBestSeller;
  final List<String> sizes;
  final List<String> sugarOptions;
  final List<String> iceOptions;
  final List<ToppingModel> toppings;

  DrinkModel({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    this.imageUrl = '',
    required this.basePrice,
    required this.category,
    this.rating = 5.0,
    this.reviewCount = 0,
    this.isAvailable = true,
    this.isBestSeller = false,
    this.sizes = const ['S', 'M', 'L'],
    this.sugarOptions = const ['0%', '25%', '50%', '75%', '100%'],
    this.iceOptions = const ['Không đá', 'Ít đá', 'Bình thường', 'Nhiều đá'],
    this.toppings = const [],
  });

  factory DrinkModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return DrinkModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      emoji: data['emoji'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      basePrice: (data['basePrice'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      rating: (data['rating'] ?? 5.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      isAvailable: data['isAvailable'] ?? true,
      isBestSeller: data['isBestSeller'] ?? false,
      sizes: List<String>.from(data['sizes'] ?? ['S', 'M', 'L']),
      sugarOptions: List<String>.from(data['sugarOptions'] ?? []),
      iceOptions: List<String>.from(data['iceOptions'] ?? []),
      toppings: (data['toppings'] as List? ?? [])
          .map((t) => ToppingModel.fromMap(Map<String, dynamic>.from(t)))
          .toList(),
    );
  }
}

// =================== TOPPING MODEL ===================
class ToppingModel {
  final String id;
  final String name;
  final double price;

  const ToppingModel({required this.id, required this.name, required this.price});

  factory ToppingModel.fromMap(Map<String, dynamic> data) {
    return ToppingModel(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'price': price};
}

// =================== CART ITEM MODEL ===================
class CartItem {
  final String cartId;
  final DrinkModel drink;
  final String selectedSize;
  final String selectedSugar;
  final String selectedIce;
  final List<ToppingModel> selectedToppings;
  int quantity;

  CartItem({
    required this.cartId,
    required this.drink,
    required this.selectedSize,
    required this.selectedSugar,
    required this.selectedIce,
    required this.selectedToppings,
    this.quantity = 1,
  });

  double get totalPrice {
    double base = drink.basePrice;
    if (selectedSize == 'S') base -= 10000;
    if (selectedSize == 'L') base += 10000;
    double toppingCost = selectedToppings.fold(0, (s, t) => s + t.price);
    return (base + toppingCost) * quantity;
  }

  String get customizationText {
    List<String> parts = [selectedSize, '$selectedSugar đường', selectedIce];
    if (selectedToppings.isNotEmpty) {
      parts.add(selectedToppings.map((t) => t.name).join(', '));
    }
    return parts.join(' · ');
  }

  Map<String, dynamic> toMap() => {
    'cartId': cartId,
    'drinkName': drink.name,
    'drinkEmoji': drink.emoji,
    'selectedSize': selectedSize,
    'selectedSugar': selectedSugar,
    'selectedIce': selectedIce,
    'selectedToppings': selectedToppings.map((t) => t.toMap()).toList(),
    'quantity': quantity,
    'basePrice': drink.basePrice,
    'drinkId': drink.id,
  };
}

// =================== ORDER MODEL ===================
enum OrderStatus { pending, confirmed, preparing, delivering, delivered, cancelled }

class OrderModel {
  final String id;
  final List<dynamic> items; 
  final String address;
  final String customerName;
  final String customerPhone;
  final double subtotal;
  final double shippingFee;
  final double discount;
  final String paymentMethod;
  final String? voucherCode;
  OrderStatus status;
  final DateTime createdAt;
  String? shipperName;
  String? shipperPhone;

  OrderModel({
    required this.id,
    required this.items,
    required this.address,
    required this.customerName,
    required this.customerPhone,
    required this.subtotal,
    this.shippingFee = 20000,
    this.discount = 0,
    required this.paymentMethod,
    this.voucherCode,
    this.status = OrderStatus.pending,
    required this.createdAt,
    this.shipperName,
    this.shipperPhone,
  });

  double get total => subtotal + shippingFee - discount;

  String get statusText {
    switch (status) {
      case OrderStatus.pending: return 'Chờ xác nhận';
      case OrderStatus.confirmed: return 'Đã xác nhận';
      case OrderStatus.preparing: return 'Đang pha chế';
      case OrderStatus.delivering: return 'Đang giao';
      case OrderStatus.delivered: return 'Đã giao';
      case OrderStatus.cancelled: return 'Đã hủy';
    }
  }

  int get statusStep {
    switch (status) {
      case OrderStatus.pending: return 0;
      case OrderStatus.confirmed: return 1;
      case OrderStatus.preparing: return 2;
      case OrderStatus.delivering: return 3;
      case OrderStatus.delivered: return 4;
      case OrderStatus.cancelled: return -1;
    }
  }

  static OrderStatus _parseStatus(String status) {
    return OrderStatus.values.firstWhere(
      (e) => e.toString().split('.').last == status, 
      orElse: () => OrderStatus.pending
    );
  }

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      items: data['items'] ?? [],
      address: data['address'] ?? '',
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      shippingFee: (data['shippingFee'] ?? 20000).toDouble(),
      discount: (data['discount'] ?? 0).toDouble(),
      paymentMethod: data['paymentMethod'] ?? '',
      voucherCode: data['voucherCode'],
      status: _parseStatus(data['status'] ?? 'pending'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      shipperName: data['shipperName'],
      shipperPhone: data['shipperPhone'],
    );
  }

  Map<String, dynamic> toMap() => {
    'address': address,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'subtotal': subtotal,
    'shippingFee': shippingFee,
    'discount': discount,
    'paymentMethod': paymentMethod,
    'voucherCode': voucherCode,
    'status': status.toString().split('.').last,
    'createdAt': FieldValue.serverTimestamp(),
    'shipperName': shipperName,
    'shipperPhone': shipperPhone,
    'items': items,
  };
}

// =================== USER MODEL ===================
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;
  final List<String> savedAddresses;
  int loyaltyPoints;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.savedAddresses = const [],
    this.loyaltyPoints = 0,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      avatarUrl: data['avatarUrl'],
      savedAddresses: List<String>.from(data['savedAddresses'] ?? []),
      loyaltyPoints: data['loyaltyPoints'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
    'avatarUrl': avatarUrl,
    'savedAddresses': savedAddresses,
    'loyaltyPoints': loyaltyPoints,
  };
}

// =================== VOUCHER MODEL ===================
class VoucherModel {
  final String code;
  final String description;
  final double discountPercent;
  final double? maxDiscount;
  final double minOrderValue;
  final DateTime expiresAt;

  VoucherModel({
    required this.code,
    required this.description,
    required this.discountPercent,
    this.maxDiscount,
    required this.minOrderValue,
    required this.expiresAt,
  });

  bool get isValid => expiresAt.isAfter(DateTime.now());

  factory VoucherModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return VoucherModel(
      code: data['code'] ?? doc.id,
      description: data['description'] ?? '',
      discountPercent: (data['discountValue'] ?? 0).toDouble(),
      maxDiscount: (data['maxDiscount'] as num?)?.toDouble(),
      minOrderValue: (data['minOrderValue'] ?? 0).toDouble(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

// =================== REVIEW MODEL ===================
class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final String drinkId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.drinkId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      drinkId: data['drinkId'] ?? '',
      rating: (data['rating'] ?? 5.0).toDouble(),
      comment: data['comment'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

// =================== NOTIFICATION MODEL ===================
class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final String type;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    this.isRead = false,
  });
}
