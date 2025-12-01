import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../models/product.dart';

class WishlistState {
  final List<Product> products;
  WishlistState({this.products = const []});

  bool get isEmpty => products.isEmpty;

  get ids => null;
  bool contains(int productId) => products.any((p) => p.id == productId);
}

class WishlistCubit extends Cubit<WishlistState> {
  final Box _box = Hive.box('wishlist');
  String? _userId;

  WishlistCubit() : super(WishlistState());

  // تعيين userId للمستخدم الحالي
  void setUserId(String userId) {
    print("🔗 Setting userId for Wishlist: $userId (current: $_userId)");
    if (_userId == userId && state.products.isNotEmpty) {
      // إذا كان نفس المستخدم والبيانات موجودة، لا حاجة لإعادة التحميل
      print("⏭️ Skipping reload - same user and data exists");
      return;
    }
    _userId = userId;
    loadFromHive();
  }

  String get _productsKey => _userId != null ? 'products_$_userId' : 'products_guest';

  void loadFromHive() {
    final raw = _box.get(_productsKey) as List<dynamic>?;
    if (raw != null) {
      final products = raw.map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList();
      print("✅ Wishlist loaded from Hive for user: $_userId, products count: ${products.length}");
      emit(WishlistState(products: products));
    } else {
      print("ℹ️ No wishlist data found in Hive for user: $_userId");
      emit(WishlistState(products: []));
    }
  }

  void add(Product product) {
    final products = List<Product>.from(state.products);
    if (!products.any((p) => p.id == product.id)) {
      products.add(product);
      _save(products);
    }
  }

  void remove(int productId) {
    final products = state.products.where((p) => p.id != productId).toList();
    _save(products);
  }

  void clear() {
    _save([]);
  }

  // مسح البيانات من الذاكرة فقط (لا يمسح من Hive)
  void clearMemory() {
    _userId = null; // إعادة تعيين userId لضمان إعادة التحميل عند تسجيل الدخول مرة أخرى
    emit(WishlistState(products: []));
  }

  void _save(List<Product> products) {
    _box.put(_productsKey, products.map((e) => e.toJson()).toList());
    print("💾 Wishlist saved to Hive for user: $_userId, products count: ${products.length}");
    emit(WishlistState(products: products));
  }
}