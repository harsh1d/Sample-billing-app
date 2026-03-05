import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:billing_app/core/di/injection.dart';
import 'package:billing_app/core/router/app_router.dart';
import 'package:billing_app/core/theme/app_theme.dart';
import 'package:billing_app/features/product/data/models/product_model.dart';
import 'package:billing_app/features/bill/data/models/bill_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter());
  Hive.registerAdapter(BillModelAdapter());
  Hive.registerAdapter(BillItemModelAdapter());
  await Hive.openBox<ProductModel>('products');
  await Hive.openBox<BillModel>('bills');

  // Setup dependency injection
  await configureDependencies();

  runApp(const BillingApp());
}

class BillingApp extends StatelessWidget {
  const BillingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Billing App',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
    );
  }
}
