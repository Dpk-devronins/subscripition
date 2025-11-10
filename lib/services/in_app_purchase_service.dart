
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class InAppPurchaseService {
 InAppPurchaseService._privateConstructor();
 static InAppPurchaseService instance = InAppPurchaseService._privateConstructor();
ValueNotifier<List<ProductDetails>> productsNotifier = ValueNotifier([]);
ValueNotifier<Set<String>> purchasedProductIds = ValueNotifier({}); 

 final InAppPurchase _iap = InAppPurchase.instance;
 bool _available = false;  

Future<void> initialize() async {
 _available = await _iap.isAvailable();
 if (_available) {
   getProducts();
   listenToPurchaseUpdates();
 } else {
   debugPrint("In-app purchases not available");
 }
}


Future<void> getProducts() async {
 const Set<String> _kIds = {'com.thriftscan.android.promo.plan'}; 
 final ProductDetailsResponse response = await _iap.queryProductDetails(_kIds);
 if (response.notFoundIDs.isNotEmpty) {
   debugPrint("Products not found");
   return;
   
 }
 productsNotifier.value = response.productDetails;

}

Future<void> buySubscription(ProductDetails productDetails) async {
  final PurchaseParam purchaseParam = PurchaseParam(
    productDetails: productDetails,
  );
  try {
    debugPrint("🛒 Initiating purchase for ${productDetails.id}");
    // Subscriptions are treated as non-consumables in StoreKit
    await _iap.buyNonConsumable(
      purchaseParam: purchaseParam,
    );
  } on PlatformException catch (e) {
    debugPrint('❌ Platform Exception: $e');
  }
}


void listenToPurchaseUpdates() {
  _iap.purchaseStream.listen((List<PurchaseDetails> purchases) {
    for (var purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
          _iap.completePurchase(purchase);
          purchasedProductIds.value = {
            ...purchasedProductIds.value,
            purchase.productID,
          };
          debugPrint("Purchased: ${purchase.productID}");
          break;

        case PurchaseStatus.restored:
          purchasedProductIds.value = {
            ...purchasedProductIds.value,
            purchase.productID,
          };
          debugPrint("Restored: ${purchase.productID}");
          break;

        case PurchaseStatus.pending:
          debugPrint("Purchase pending for ${purchase.productID}");
          break;

        case PurchaseStatus.canceled:
          debugPrint("Purchase canceled for ${purchase.productID}");
          break;

        case PurchaseStatus.error:
          debugPrint("Purchase error: ${purchase.error}");
          break;
      }
    }
  });
}

Future<void> restorePurchases() async {
 await _iap.restorePurchases();
}
}


