import 'package:ecommerce/cubits/cart_cubit.dart';
import 'package:ecommerce/cubits/settings_cubit.dart';
import 'package:ecommerce/cubits/wishlist_cubit.dart';
import 'package:ecommerce/cubits/auth_cubit.dart';
import 'package:ecommerce/pages/cart_page.dart';
import 'package:ecommerce/pages/home_page.dart';
import 'package:ecommerce/pages/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int selectedIndex = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // ربط Cart و Wishlist بالمستخدم عند تحميل الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeUserData();
    });
  }

  void _initializeUserData() {
    if (_initialized) return;
    
    final authState = context.read<AuthCubit>().state;
    if (authState.isAuthenticated && authState.user != null) {
      final userId = authState.user!['id'] as String?;
      if (userId != null) {
        context.read<CartCubit>().setUserId(userId);
        context.read<WishlistCubit>().setUserId(userId);
        _initialized = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // التأكد من ربط البيانات عند بناء الصفحة
    _initializeUserData();
    
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, authState) {
        // عند تغيير حالة المصادقة، قم بربط Cart و Wishlist
        if (authState.isAuthenticated && authState.user != null) {
          final userId = authState.user!['id'] as String?;
          if (userId != null) {
            context.read<CartCubit>().setUserId(userId);
            context.read<WishlistCubit>().setUserId(userId);
          }
        } else if (!authState.isAuthenticated) {
          // عند تسجيل الخروج، امسح البيانات من الذاكرة فقط (لا تمسح من Hive)
          // البيانات محفوظة في Hive وستتم إعادة تحميلها عند تسجيل الدخول مرة أخرى
          context.read<CartCubit>().clearMemory();
          context.read<WishlistCubit>().clearMemory();
        }
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final pages = [
      const HomePage(),
      const CartPage(),
      // Wishlist Page
      BlocBuilder<WishlistCubit, WishlistState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("Wishlist"),
              actions: [
                if (!state.isEmpty)
                  IconButton(
                    onPressed: () {
                      context.read<WishlistCubit>().clear();
                    },
                    icon: const Icon(Icons.delete),
                  ),
              ],
            ),
            body: state.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text(
                    "Wishlist is empty",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: Image.network(
                      product.thumbnail,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(product.title),
                    subtitle: Text("\$${product.price.toStringAsFixed(2)}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        context.read<WishlistCubit>().remove(product.id);
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      // Profile Page with Dark Mode Toggle
      BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          final isDark = settingsState.themeMode == ThemeMode.dark;

          return BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final user = authState.user;
              final firstName = user?['firstName'] ?? '';
              final lastName = user?['lastName'] ?? '';
              final username = user?['username'] ?? '';
              final email = user?['email'] ?? '';
              final displayName = firstName.isNotEmpty || lastName.isNotEmpty
                  ? '$firstName $lastName'.trim()
                  : username.isNotEmpty
                      ? username
                      : 'User';

              return Scaffold(
                appBar: AppBar(
                  title: const Text("Profile"),
                ),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.person, size: 50, color: Colors.white),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        displayName,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        email.isNotEmpty ? email : 'No email',
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 40),
                      const Divider(),
                      const SizedBox(height: 20),
                      // User Info
                      if (username.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.person, color: Colors.blue),
                          title: const Text("Username"),
                          trailing: Text(
                            username,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      if (firstName.isNotEmpty || lastName.isNotEmpty) ...[
                        if (firstName.isNotEmpty)
                          ListTile(
                            leading: const Icon(Icons.badge, color: Colors.blue),
                            title: const Text("First Name"),
                            trailing: Text(
                              firstName,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        if (lastName.isNotEmpty)
                          ListTile(
                            leading: const Icon(Icons.badge, color: Colors.blue),
                            title: const Text("Last Name"),
                            trailing: Text(
                              lastName,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                      // Dark Mode Toggle
                      ListTile(
                        leading: Icon(
                          isDark ? Icons.dark_mode : Icons.light_mode,
                          color: isDark ? Colors.yellow : Colors.orange,
                        ),
                        title: const Text("Dark Mode"),
                        trailing: Switch(
                          value: isDark,
                          onChanged: (_) {
                            context.read<SettingsCubit>().toggleTheme();
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Language
                      ListTile(
                        leading: const Icon(Icons.language, color: Colors.blue),
                        title: const Text("Language"),
                        trailing: Text(
                          settingsState.locale.languageCode == 'ar' ? 'العربية' : 'English',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        onTap: () {
                          final currentLang = settingsState.locale.languageCode;
                          final newLang = currentLang == 'ar' ? 'en' : 'ar';
                          context.read<SettingsCubit>().setLanguage(newLang);
                        },
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 20),
                      ListTile(
                        leading: const Icon(Icons.info_outline, color: Colors.green),
                        title: const Text("About App"),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {},
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text("Logout"),
                        onTap: () async {
                          await context.read<AuthCubit>().logout();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (route) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    ];

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          return BlocBuilder<WishlistCubit, WishlistState>(
            builder: (context, wishlistState) {
              return NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: "Home",
                  ),
                  NavigationDestination(
                    icon: Stack(
                      children: [
                        const Icon(Icons.shopping_cart_outlined),
                        if (!cartState.isEmpty)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: CircleAvatar(
                              radius: 8,
                              backgroundColor: Colors.red,
                              child: Text(
                                cartState.totalProducts.toString(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    label: "Cart",
                  ),
                  NavigationDestination(
                    icon: Stack(
                      children: [
                        const Icon(Icons.favorite_outline),
                        if (!wishlistState.isEmpty)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: CircleAvatar(
                              radius: 8,
                              backgroundColor: Colors.pink,
                              child: Text(
                                wishlistState.products.length.toString(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    label: "Wishlist",
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    label: "Profile",
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}