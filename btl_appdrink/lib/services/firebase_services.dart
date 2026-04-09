import 'package:cloud_firestore/cloud_firestore.dart';

/// Chạy hàm này 1 lần từ AdminScreen để seed dữ liệu ban đầu vào Firestore.
/// Sau khi seed xong, có thể xóa hoặc disable nút seed.
class FirebaseSeedService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> seedAll() async {
    await seedCategories();
    await seedToppings();
    await seedDrinks();
    await seedVouchers();
  }

  static Future<void> seedCategories() async {
    final cats = [
      {'name': 'Cà phê',  'slug': 'coffee', 'emoji': '☕', 'sortOrder': 1},
      {'name': 'Trà sữa', 'slug': 'tea',    'emoji': '🧋', 'sortOrder': 2},
      {'name': 'Matcha',  'slug': 'matcha', 'emoji': '🍵', 'sortOrder': 3},
      {'name': 'Nước ép', 'slug': 'juice',  'emoji': '🥤', 'sortOrder': 4},
    ];
    for (final c in cats) {
      await _db.collection('categories').doc(c['slug'] as String).set(c);
    }
  }

  static Future<void> seedToppings() async {
    final tops = [
      {'name': 'Trân châu đen',      'price': 10000, 'isActive': true},
      {'name': 'Trân châu trắng',    'price': 10000, 'isActive': true},
      {'name': 'Thạch cà phê',       'price': 10000, 'isActive': true},
      {'name': 'Pudding',            'price': 10000, 'isActive': true},
      {'name': 'Kem cheese',         'price': 15000, 'isActive': true},
      {'name': 'Thạch lô hội',       'price': 10000, 'isActive': true},
      {'name': 'Hạt trân châu vàng', 'price': 12000, 'isActive': true},
    ];
    for (final t in tops) {
      await _db.collection('toppings').add(t);
    }
  }

  static Future<void> seedDrinks() async {
    // Lấy toppings đã seed
    final tSnap = await _db.collection('toppings').get();
    final allToppings = tSnap.docs.map((d) => {'id': d.id, 'name': d['name'], 'price': d['price']}).toList();
    final coffeeToppings = allToppings;
    final teaToppings    = allToppings;
    final matchaToppings = allToppings;

    final drinks = [
      // Coffee
      _drink('Bạc xỉu',       '☕', 39000, 'coffee', 'Cà phê', 'Cà phê sữa đặc truyền thống, thơm ngậy và béo ngậy',                   true,  coffeeToppings, 1),
      _drink('Cà phê sữa đá', '🧊', 30000, 'coffee', 'Cà phê', 'Cà phê phin đậm đà pha cùng sữa đặc, thêm đá lạnh sảng khoái',          false, coffeeToppings, 2),
      _drink('Cà phê đen',    '🖤', 25000, 'coffee', 'Cà phê', 'Cà phê phin Arabica nguyên chất, đậm đà và thơm lừng',                   false, [], 3,
          sugarOptions: ['Không đường', 'Ít đường', 'Vừa đường']),
      _drink('Cold brew',     '🫙', 55000, 'coffee', 'Cà phê', 'Cà phê ngâm lạnh 18 tiếng, vị cà phê tinh tế không đắng gắt',            true,  [], 4,
          sugarOptions: ['0%', '25%', '50%'], iceOptions: ['Không đá', 'Ít đá', 'Bình thường']),
      // Tea
      _drink('Trà sữa Oolong', '🧋', 45000, 'tea', 'Trà sữa', 'Trà oolong thượng hạng pha cùng sữa tươi New Zealand, thanh tao',         true,  teaToppings, 1),
      _drink('Trà sữa Thái',   '🟠', 42000, 'tea', 'Trà sữa', 'Trà Thái đặc trưng màu cam rực rỡ, béo ngậy và ngọt dịu',                false, teaToppings, 2),
      _drink('Hồng trà sữa',   '🌹', 40000, 'tea', 'Trà sữa', 'Hồng trà Assam đậm vị pha cùng sữa tươi, thanh mát',                     false, teaToppings, 3),
      // Matcha
      _drink('Matcha latte',   '🍵', 48000, 'matcha', 'Matcha', 'Matcha Nhật Bản grade A pha cùng sữa yến mạch, màu xanh mướt',           true,  matchaToppings, 1),
      _drink('Matcha đá xay',  '🍦', 55000, 'matcha', 'Matcha', 'Matcha xay nhuyễn cùng đá và kem tươi, mát lạnh hảo hạng',              true,  matchaToppings, 2,
          sugarOptions: ['0%', '25%', '50%'], iceOptions: ['Đá xay']),
      // Juice
      _drink('Nước ép cam',   '🍊', 35000, 'juice', 'Nước ép', 'Cam tươi 100% không pha thêm nước, giàu vitamin C',                       false, [], 1,
          sugarOptions: ['Không đường', 'Ít đường', 'Vừa đường'], iceOptions: ['Không đá', 'Ít đá', 'Bình thường']),
      _drink('Sinh tố bơ',    '🥑', 52000, 'juice', 'Nước ép', 'Bơ Đắk Lắk chín mềm xay cùng sữa đặc và đá bào mịn',                    false, [], 2,
          sugarOptions: ['Không đường', 'Ít đường', 'Vừa đường'], iceOptions: ['Không đá', 'Ít đá', 'Bình thường']),
      _drink('Dứa ép',        '🍍', 35000, 'juice', 'Nước ép', 'Dứa tươi nguyên chất ép lạnh, thơm ngọt chua thanh',                      false, [], 3,
          sugarOptions: ['Không đường', 'Ít đường', 'Vừa đường'], iceOptions: ['Không đá', 'Ít đá', 'Bình thường']),
    ];

    for (final d in drinks) {
      await _db.collection('drinks').add(d);
    }
  }

  static Map<String, dynamic> _drink(
      String name, String emoji, double price, String category, String categoryName, String desc,
      bool isBestSeller, List<Map<String, dynamic>> toppings, int sortOrder, {
        List<String>? sugarOptions,
        List<String>? iceOptions,
      }) => {
    'name': name, 'emoji': emoji, 'basePrice': price,
    'category': category, 'categoryName': categoryName,
    'description': desc, 'imageUrl': '', 'isBestSeller': isBestSeller,
    'isAvailable': true, 'rating': 0.0, 'reviewCount': 0,
    'sizes': ['S', 'M', 'L'],
    'sugarOptions': sugarOptions ?? ['0%', '25%', '50%', '75%', '100%'],
    'iceOptions': iceOptions ?? ['Không đá', 'Ít đá', 'Bình thường', 'Nhiều đá'],
    'toppings': toppings, 'sortOrder': sortOrder,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static Future<void> seedVouchers() async {
    final vouchers = [
      {
        'code': 'BEAN20', 'description': 'Giảm 20% tối đa 30.000đ (đơn từ 50.000đ)',
        'discountType': 'percent', 'discountValue': 20.0, 'maxDiscount': 30000.0,
        'minOrderValue': 50000.0, 'usageLimit': 500, 'usedCount': 0,
        'isActive': true, 'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
      },
      {
        'code': 'FREESHIP', 'description': 'Miễn phí vận chuyển cho mọi đơn hàng',
        'discountType': 'fixed', 'discountValue': 20000.0, 'maxDiscount': 20000.0,
        'minOrderValue': 0.0, 'usageLimit': 200, 'usedCount': 0,
        'isActive': true, 'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 15))),
      },
      {
        'code': 'NEWUSER', 'description': 'Giảm 50% tối đa 50.000đ cho đơn đầu tiên',
        'discountType': 'percent', 'discountValue': 50.0, 'maxDiscount': 50000.0,
        'minOrderValue': 30000.0, 'usageLimit': 100, 'usedCount': 0,
        'isActive': true, 'expiresAt': Timestamp.fromDate(DateTime.now().add(const Duration(days: 7))),
      },
    ];
    for (final v in vouchers) {
      await _db.collection('vouchers').doc(v['code'] as String).set(v);
    }
  }
}