import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:billing_app/core/di/injection.dart';
import 'package:billing_app/features/product/presentation/bloc/product_bloc.dart';
import 'package:billing_app/features/product/presentation/bloc/product_event.dart';
import 'package:billing_app/features/product/presentation/bloc/product_state.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_event.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  MobileScannerController? _controller;
  bool _processed = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ProductBloc>()),
        BlocProvider.value(value: sl<CartBloc>()),
      ],
      child: BlocListener<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductFound) {
            context.read<CartBloc>().add(AddToCartEvent(state.product));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Added: ${state.product.name}'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 1),
              ),
            );
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) {
                setState(() => _processed = false);
                _controller?.start();
              }
            });
          } else if (state is ProductNotFound) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Product not found: ${state.barcode}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 2),
              ),
            );
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                setState(() => _processed = false);
                _controller?.start();
              }
            });
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Scan Barcode'),
            actions: [
              IconButton(
                icon: const Icon(Icons.flash_on),
                onPressed: () => _controller?.toggleTorch(),
              ),
              TextButton.icon(
                onPressed: () => context.push('/cart'),
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                label: const Text('Cart', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          body: Stack(
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: (capture) {
                  if (_processed) return;
                  final barcode = capture.barcodes.firstOrNull?.rawValue;
                  if (barcode != null) {
                    setState(() => _processed = true);
                    _controller?.stop();
                    context
                        .read<ProductBloc>()
                        .add(SearchProductByBarcodeEvent(barcode));
                  }
                },
              ),
              // Scanner overlay
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Point camera at barcode',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
