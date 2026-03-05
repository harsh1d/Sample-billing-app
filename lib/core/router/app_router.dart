import 'package:go_router/go_router.dart';
import 'package:billing_app/features/home/presentation/pages/home_page.dart';
import 'package:billing_app/features/product/presentation/pages/product_list_page.dart';
import 'package:billing_app/features/product/presentation/pages/add_product_page.dart';
import 'package:billing_app/features/cart/presentation/pages/cart_page.dart';
import 'package:billing_app/features/scanner/presentation/pages/scanner_page.dart';
import 'package:billing_app/features/bill/presentation/pages/bill_history_page.dart';
import 'package:billing_app/features/bill/presentation/pages/bill_detail_page.dart';
import 'package:billing_app/features/printer/presentation/pages/printer_page.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(path: '/products', builder: (context, state) => const ProductListPage()),
      GoRoute(path: '/products/add', builder: (context, state) => const AddProductPage()),
      GoRoute(path: '/cart', builder: (context, state) => const CartPage()),
      GoRoute(path: '/scan', builder: (context, state) => const ScannerPage()),
      GoRoute(path: '/bills', builder: (context, state) => const BillHistoryPage()),
      GoRoute(
        path: '/bills/:id',
        builder: (context, state) {
          final bill = state.extra as BillEntity;
          return BillDetailPage(bill: bill);
        },
      ),
      GoRoute(
        path: '/printer',
        builder: (context, state) => PrinterPage(bill: state.extra as BillEntity?),
      ),
    ],
  );
}
