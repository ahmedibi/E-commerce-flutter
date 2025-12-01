import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, required this.quantity});

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
    product: Product.fromJson(Map<String, dynamic>.from(j['product'])),
    quantity: (j['quantity'] as num).toInt(),
  );
}

class CartState {
  final List<CartItem> items;
  CartState({this.items = const []});

  double get totalAmount => items.fold(0.0, (p, e) => p + e.product.price * e.quantity);
  int get totalItems => items.fold(0, (p, e) => p + e.quantity);
  int get totalProducts => items.length;
  bool get isEmpty => items.isEmpty;
}

class CartCubit extends Cubit<CartState> {
  final Box _box = Hive.box('cart');
  String? _userId;

  CartCubit() : super(CartState());

  // تعيين userId للمستخدم الحالي
  void setUserId(String userId) {
    print("🔗 Setting userId for Cart: $userId (current: $_userId)");
    if (_userId == userId && state.items.isNotEmpty) {
      // إذا كان نفس المستخدم والبيانات موجودة، لا حاجة لإعادة التحميل
      print("⏭️ Skipping reload - same user and data exists");
      return;
    }
    _userId = userId;
    loadFromHive();
  }

  String get _itemsKey => _userId != null ? 'items_$_userId' : 'items_guest';

  void loadFromHive() {
    final raw = _box.get(_itemsKey) as List<dynamic>?;
    if (raw != null) {
      final items = raw.map((e) => CartItem.fromJson(Map<String, dynamic>.from(e))).toList();
      print("✅ Cart loaded from Hive for user: $_userId, items count: ${items.length}");
      emit(CartState(items: items));
    } else {
      print("ℹ️ No cart data found in Hive for user: $_userId");
      emit(CartState(items: []));
    }
  }

  void addToCart(Product product) {
    final existsIndex = state.items.indexWhere((i) => i.product.id == product.id);
    final items = List<CartItem>.from(state.items);
    if (existsIndex == -1) {
      items.add(CartItem(product: product, quantity: 1));
    } else {
      items[existsIndex].quantity += 1;
    }
    _save(items);
  }

  void increase(String productId) {
    final items = List<CartItem>.from(state.items);
    final idx = items.indexWhere((i) => i.product.id.toString() == productId.toString());
    if (idx != -1) {
      items[idx].quantity += 1;
      _save(items);
    }
  }

  void decrease(String productId) {
    final items = List<CartItem>.from(state.items);
    final idx = items.indexWhere((i) => i.product.id.toString() == productId.toString());
    if (idx != -1 && items[idx].quantity > 1) {
      items[idx].quantity -= 1;
      _save(items);
    }
  }

  void remove(String productId) {
    final items = state.items.where((i) => i.product.id.toString() != productId.toString()).toList();
    _save(items);
  }

  void clear() {
    _save([]);
  }

  // مسح البيانات من الذاكرة فقط (لا يمسح من Hive)
  void clearMemory() {
    _userId = null; // إعادة تعيين userId لضمان إعادة التحميل عند تسجيل الدخول مرة أخرى
    emit(CartState(items: []));
  }

  void _save(List<CartItem> items) {
    _box.put(_itemsKey, items.map((e) => e.toJson()).toList());
    print("💾 Cart saved to Hive for user: $_userId, items count: ${items.length}");
    emit(CartState(items: items));
  }
}