import 'package:flutter/material.dart';
import 'package:subscription_demo/myhome_page.dart';
import 'package:subscription_demo/services/in_app_purchase_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  InAppPurchaseService.instance.initialize();
  
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHomePage(),
    ),
  );
}
