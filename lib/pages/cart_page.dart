import 'package:ecommerce/l10n/app_localizations.dart' hide AppLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/cart_cubit.dart';
import '../l10n/app_localizations.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(t.translate('cart_empty')),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(t.translate('cart_empty') == "Your Cart is empty" ? "Cart" : "سلة التسوق"),
            actions: [
              IconButton(
                onPressed: () {
                  context.read<CartCubit>().clear();
                },
                icon: const Icon(Icons.delete),
              )
            ],
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final item = state.items[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: Image.network(
                    item.product.thumbnail,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(item.product.title),
                  subtitle: Text("\$${item.product.price.toStringAsFixed(2)}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          context.read<CartCubit>().decrease(item.product.id.toString());
                        },
                      ),
                      Text("${item.quantity}"),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          context.read<CartCubit>().increase(item.product.id.toString());
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          context.read<CartCubit>().remove(item.product.id.toString());
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          bottomSheet: Container(
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${t.translate('total_products')}: ${state.totalProducts}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  "${t.translate('total_items')}: ${state.totalItems}",
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  "${t.translate('total_amount')}: \$${state.totalAmount.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final cartCubit = context.read<CartCubit>();
                      if (!cartCubit.state.isEmpty) {
                        cartCubit.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t.translate('order_placed'))),
                        );
                      }
                    },
                    child: Text(t.translate('order_now')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
