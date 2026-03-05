import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:billing_app/core/di/injection.dart';
import 'package:billing_app/core/utils/formatters.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_event.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_state.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_bloc.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_event.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_state.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<CartBloc>()),
        BlocProvider(create: (_) => sl<BillBloc>()),
      ],
      child: BlocListener<BillBloc, BillState>(
        listener: (context, state) {
          if (state is BillSaved) {
            context.read<CartBloc>().add(ClearCartEvent());
            context.go('/bills/${state.bill.id}', extra: state.bill);
          } else if (state is BillError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Cart'),
            actions: [
              BlocBuilder<CartBloc, CartState>(
                builder: (context, state) {
                  if (state.items.isEmpty) return const SizedBox();
                  return IconButton(
                    icon: const Icon(Icons.delete_sweep),
                    tooltip: 'Clear Cart',
                    onPressed: () =>
                        context.read<CartBloc>().add(ClearCartEvent()),
                  );
                },
              ),
            ],
          ),
          body: BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              if (cartState.items.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Cart is empty.\nScan a product to add.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: cartState.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = cartState.items[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      Text(
                                          AppFormatters.currency(
                                              item.product.price),
                                          style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline),
                                      onPressed: () => context
                                          .read<CartBloc>()
                                          .add(UpdateQuantityEvent(
                                              item.product.id,
                                              item.quantity - 1)),
                                    ),
                                    Text('${item.quantity}',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline),
                                      onPressed: () => context
                                          .read<CartBloc>()
                                          .add(UpdateQuantityEvent(
                                              item.product.id,
                                              item.quantity + 1)),
                                    ),
                                  ],
                                ),
                                Text(
                                  AppFormatters.currency(item.totalPrice),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _CartSummary(cartState: cartState),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/scan'),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan'),
          ),
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final CartState cartState;
  const _CartSummary({required this.cartState});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, -2))
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            _Row('Subtotal', AppFormatters.currency(cartState.subtotal)),
            const SizedBox(height: 4),
            _Row('Tax (18%)', AppFormatters.currency(cartState.taxAmount),
                color: Colors.orange),
            const Divider(height: 16),
            _Row('Total', AppFormatters.currency(cartState.total),
                bold: true, large: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: BlocBuilder<BillBloc, BillState>(
                builder: (context, billState) {
                  return ElevatedButton.icon(
                    onPressed: billState is BillLoading
                        ? null
                        : () => _generateBill(context),
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Generate Bill'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _generateBill(BuildContext context) {
    final cartState = context.read<CartBloc>().state;
    final bill = BillEntity(
      id: const Uuid().v4(),
      items: cartState.items
          .map((i) => BillItem(
                productId: i.product.id,
                productName: i.product.name,
                price: i.product.price,
                quantity: i.quantity,
              ))
          .toList(),
      subtotal: cartState.subtotal,
      taxAmount: cartState.taxAmount,
      total: cartState.total,
      createdAt: DateTime.now(),
    );
    context.read<BillBloc>().add(SaveBillEvent(bill));
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool large;
  final Color? color;

  const _Row(this.label, this.value,
      {this.bold = false, this.large = false, this.color});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: large ? 16 : 14,
      color: color,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}
