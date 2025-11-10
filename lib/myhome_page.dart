import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:subscription_demo/services/in_app_purchase_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Subscriptionss")),
      body: ValueListenableBuilder<List<ProductDetails>>(
        valueListenable: InAppPurchaseService.instance.productsNotifier,
        builder: (context, products, child) {
          if (products.isEmpty) {
            return const Center(child: Text("⏳ Loading products..."));
          }

          return ValueListenableBuilder<Set<String>>(
            valueListenable: InAppPurchaseService.instance.purchasedProductIds,
            builder: (context, purchasedProductIds, child) {
              return ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  ProductDetails product = products[index];
                  bool isPurchased = purchasedProductIds.contains(product.id);

                  return Card(
                    margin: const EdgeInsets.all(12),
                    child: ListTile(
                      title: Text(product.title),
                      subtitle: Text(product.description),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPurchased
                              ? Colors.green
                              : Colors.blue,
                        ),
                        onPressed: isPurchased
                            ? null
                            : () {
                                debugPrint(
                                  "🛒 Buy button clicked for: ${product.id}",
                                );
                                InAppPurchaseService.instance.buySubscription(
                                  product,
                                );
                              },
                        child: Text(
                          isPurchased ? "Subscribed" : "Buy ${product.price}",
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await InAppPurchaseService.instance.restorePurchases();
        },
        child: const Icon(Icons.restore),
      ),
    );
  }
}
