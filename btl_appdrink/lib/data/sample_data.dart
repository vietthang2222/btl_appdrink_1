import '../models/models.dart';

class SampleData {
  static final List<ToppingModel> allToppings = [
    ToppingModel(id: 't1', name: 'Trân châu đen', price: 10000),
    ToppingModel(id: 't2', name: 'Trân châu trắng', price: 10000),
    ToppingModel(id: 't3', name: 'Thạch cà phê', price: 10000),
    ToppingModel(id: 't4', name: 'Pudding', price: 10000),
    ToppingModel(id: 't5', name: 'Kem cheese', price: 15000),
    ToppingModel(id: 't6', name: 'Thạch lô hội', price: 10000),
    ToppingModel(id: 't7', name: 'Hạt trân châu vàng', price: 12000),
  ];

  static final List<DrinkModel> drinks = [
    DrinkModel(
      id: 'd1', name: 'Bạc xỉu', emoji: '☕',
      description: 'Cà phê sữa đặc truyền thống, thơm ngậy và béo ngậy',
      basePrice: 39000, category: 'coffee',
      rating: 4.9, reviewCount: 312, isBestSeller: true, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd2', name: 'Cà phê sữa đá', emoji: '🧊',
      description: 'Cà phê phin đậm đà pha cùng sữa đặc, thêm đá lạnh sảng khoái',
      basePrice: 30000, category: 'coffee',
      rating: 4.8, reviewCount: 287, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd3', name: 'Trà sữa Oolong', emoji: '🧋',
      description: 'Trà oolong thượng hạng pha cùng sữa tươi New Zealand, thanh tao',
      basePrice: 45000, category: 'tea',
      rating: 4.9, reviewCount: 521, isBestSeller: true, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd4', name: 'Trà sữa Thái', emoji: '🟠',
      description: 'Trà Thái đặc trưng màu cam rực rỡ, béo ngậy và ngọt dịu',
      basePrice: 42000, category: 'tea',
      rating: 4.7, reviewCount: 198, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd5', name: 'Matcha latte', emoji: '🍵',
      description: 'Matcha Nhật Bản grade A pha cùng sữa yến mạch, màu xanh mướt',
      basePrice: 48000, category: 'matcha',
      rating: 4.9, reviewCount: 289, isBestSeller: true, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd6', name: 'Nước ép cam', emoji: '🍊',
      description: 'Cam tươi 100% không pha thêm nước, giàu vitamin C',
      basePrice: 35000, category: 'juice',
      rating: 4.8, reviewCount: 143, toppings: [],
      sugarOptions: ['Không đường', 'Ít đường', 'Vừa đường'],
    ),
    DrinkModel(
      id: 'd7', name: 'Cà phê đen', emoji: '🖤',
      description: 'Cà phê phin Arabica nguyên chất, đậm đà và thơm lừng',
      basePrice: 25000, category: 'coffee',
      rating: 4.7, reviewCount: 412, toppings: [],
    ),
    DrinkModel(
      id: 'd8', name: 'Sinh tố bơ', emoji: '🥑',
      description: 'Bơ Đắk Lắk chín mềm xay cùng sữa đặc và đá bào mịn',
      basePrice: 52000, category: 'juice',
      rating: 4.8, reviewCount: 167, toppings: [],
    ),
    DrinkModel(
      id: 'd9', name: 'Hồng trà sữa', emoji: '🌹',
      description: 'Hồng trà Assam đậm vị pha cùng sữa tươi, thanh mát',
      basePrice: 40000, category: 'tea',
      rating: 4.6, reviewCount: 203, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd10', name: 'Matcha đá xay', emoji: '🍦',
      description: 'Matcha xay nhuyễn cùng đá và kem tươi, mát lạnh hảo hạng',
      basePrice: 55000, category: 'matcha',
      rating: 4.8, reviewCount: 178, isBestSeller: true, toppings: allToppings,
    ),
    DrinkModel(
      id: 'd11', name: 'Dứa ép', emoji: '🍍',
      description: 'Dứa tươi nguyên chất ép lạnh, thơm ngọt chua thanh',
      basePrice: 35000, category: 'juice',
      rating: 4.5, reviewCount: 89, toppings: [],
    ),
    DrinkModel(
      id: 'd12', name: 'Cold brew', emoji: '🫙',
      description: 'Cà phê ngâm lạnh 18 tiếng, vị cà phê tinh tế không đắng gắt',
      basePrice: 55000, category: 'coffee',
      rating: 4.9, reviewCount: 241, isBestSeller: true, toppings: [],
    ),
  ];

  static final List<VoucherModel> vouchers = [
    VoucherModel(
      code: 'BEAN20',
      description: 'Giảm 20% tối đa 30.000đ',
      discountPercent: 20,
      maxDiscount: 30000,
      minOrderValue: 50000,
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    ),
    VoucherModel(
      code: 'FREESHIP',
      description: 'Miễn phí vận chuyển',
      discountPercent: 100,
      maxDiscount: 20000,
      minOrderValue: 0,
      expiresAt: DateTime.now().add(const Duration(days: 15)),
    ),
    VoucherModel(
      code: 'NEWUSER',
      description: 'Giảm 50% cho đơn đầu tiên',
      discountPercent: 50,
      maxDiscount: 50000,
      minOrderValue: 30000,
      expiresAt: DateTime.now().add(const Duration(days: 7)),
    ),
  ];

  static final List<String> categories = [
    'Tất cả', 'Cà phê', 'Trà sữa', 'Matcha', 'Nước ép',
  ];

  static String getCategoryKey(String label) {
    switch (label) {
      case 'Cà phê': return 'coffee';
      case 'Trà sữa': return 'tea';
      case 'Matcha': return 'matcha';
      case 'Nước ép': return 'juice';
      default: return 'all';
    }
  }

  static final List<OrderModel> sampleOrders = [
    OrderModel(
      id: '#DH2025001',
      items: [],
      address: '12 Hai Bà Trưng, Quận 1',
      customerName: 'Nguyễn Thị Lan',
      customerPhone: '0901234567',
      subtotal: 75000,
      paymentMethod: 'COD',
      status: OrderStatus.delivering,
      createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
      shipperName: 'Trần Văn Hùng',
      shipperPhone: '0987654321',
    ),
    OrderModel(
      id: '#DH2025000',
      items: [],
      address: '45 Nguyễn Du, Quận 1',
      customerName: 'Nguyễn Thị Lan',
      customerPhone: '0901234567',
      subtotal: 90000,
      paymentMethod: 'MoMo',
      status: OrderStatus.delivered,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  static final List<ReviewModel> sampleReviews = [
    ReviewModel(id: 'r1', userId: 'u1', userName: 'Minh Anh', drinkId: 'd1',
        rating: 5.0, comment: 'Bạc xỉu ngon tuyệt, đậm đà vừa miệng. Sẽ order lại!',
        createdAt: DateTime.now().subtract(const Duration(days: 2))),
    ReviewModel(id: 'r2', userId: 'u2', userName: 'Thu Hương', drinkId: 'd3',
        rating: 5.0, comment: 'Trà sữa oolong thơm ngon, trân châu dai vừa. Rất hài lòng!',
        createdAt: DateTime.now().subtract(const Duration(days: 1))),
    ReviewModel(id: 'r3', userId: 'u3', userName: 'Quang Huy', drinkId: 'd5',
        rating: 4.5, comment: 'Matcha chuẩn vị Nhật, không quá ngọt. Giá hơi cao nhưng chất lượng.',
        createdAt: DateTime.now().subtract(const Duration(hours: 5))),
  ];
}