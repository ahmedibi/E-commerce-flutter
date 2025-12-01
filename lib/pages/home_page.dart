// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/product_cubit.dart';
import '../cubits/wishlist_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/my_list_tile.dart';
import '../widgets/my_text_title.dart';
import '../l10n/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.translate('shop')),
        actions: [

          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              final isDark = state.themeMode == ThemeMode.dark;
              return IconButton(
                onPressed: () {
                  context.read<SettingsCubit>().toggleTheme();
                },
                icon: Icon(
                  isDark ? Icons.light_mode : Icons.dark_mode,
                  color: isDark ? Colors.yellow : Colors.grey[700],
                ),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              final settingsCubit = context.read<SettingsCubit>();
              if (settingsCubit.state.locale.languageCode == 'en') {
                settingsCubit.setLanguage('ar');
              } else {
                settingsCubit.setLanguage('en');
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 20),
                  Text('Error: ${state.error}'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductCubit>().fetchProducts();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final products = state.products;

          if (products.isEmpty) {
            return Center(
              child: Text(t.translate('no_products')),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Latest Products Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MyTextTitle(text: t.translate('latest_products')),
                      MyTextTitle(text: t.translate('see_all')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length > 10 ? 10 : products.length,
                      itemBuilder: (c, idx) => Container(
                        width: 180,
                        margin: const EdgeInsets.only(right: 12),
                        child: MyListTile(product: products[idx]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // All Products Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MyTextTitle(text: t.translate('all_products')), // إضافة المفتاح
                      Text(
                        '${products.length} ${t.translate('items')}', // إضافة المفتاح
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 280,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: products.length,
                    itemBuilder: (c, idx) => MyListTile(product: products[idx]),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
