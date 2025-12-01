import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'welcome': 'Welcome to Shop App',
      'choose_language': 'Choose your language',
      'latest_products': 'Latest Products',
      'see_all': 'See All',
      'all_products': 'All Products',
      'items': 'items',
      'retry': 'Retry',
      'order_placed': 'Order placed!',
      'cart_empty': 'Your Cart is empty',
      'total_products': 'Total Products',
      'total_items': 'Total Items',
      'total_amount': 'Total',
      'order_now': 'Order Now',
      'no_products': 'No products available',
      'product_details': 'Product Details',
      'add_to_cart': 'Add to cart',
      'already_in_cart': 'Already in cart',
      'cart': 'Cart',
      'wishlist': 'Wishlist',
      'profile': 'Profile',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'about_app': 'About App',
      'logout': 'Logout',
    },
    'ar': {
      'welcome': 'مرحبًا بك في تطبيق المتجر',
      'choose_language': 'اختر لغتك',
      'latest_products': 'أحدث المنتجات',
      'see_all': 'عرض الكل',
      'all_products': 'جميع المنتجات',
      'items': 'عنصر',
      'retry': 'إعادة المحاولة',
      'order_placed': 'تم تقديم الطلب!',
      'cart_empty': 'سلة التسوق فارغة',
      'total_products': 'إجمالي المنتجات',
      'total_items': 'إجمالي العناصر',
      'total_amount': 'الإجمالي',
      'order_now': 'اطلب الآن',
      'no_products': 'لا توجد منتجات',
      'product_details': 'تفاصيل المنتج',
      'add_to_cart': 'أضف إلى السلة',
      'already_in_cart': 'موجود بالفعل في السلة',
      'cart': 'سلة التسوق',
      'wishlist': 'المفضلة',
      'profile': 'الملف الشخصي',
      'dark_mode': 'الوضع الليلي',
      'language': 'اللغة',
      'about_app': 'عن التطبيق',
      'logout': 'تسجيل الخروج',
    }
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
