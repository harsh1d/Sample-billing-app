import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:billing_app/core/di/injection.dart';
import 'package:billing_app/core/utils/formatters.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_bloc.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_event.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_state.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<BillBloc>()..add(LoadBillsEvent())),
        BlocProvider.value(value: sl<CartBloc>()),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('POS Billing'),
          actions: [
            IconButton(
              icon: const Icon(Icons.inventory_2_outlined),
              tooltip: 'Products',
              onPressed: () => context.push('/products'),
            ),
            IconButton(
              icon: const Icon(Icons.print),
              tooltip: 'Printer',
              onPressed: () => context.push('/printer'),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Today stats
              BlocBuilder<BillBloc, BillState>(
                builder: (context, state) {
                  int todayCount = 0;
                  double todayTotal = 0;
                  if (state is BillsLoaded) {
                    final now = DateTime.now();
                    final todayBills = state.bills.where((b) =>
                        b.createdAt.year == now.year &&
                        b.createdAt.month == now.month &&
                        b.createdAt.day == now.day);
                    todayCount = todayBills.length;
                    todayTotal = todayBills.fold(0, (s, b) => s + b.total);
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.receipt_long,
                          title: "Today's Bills",
                          value: '$todayCount',
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.currency_rupee,
                          title: "Today's Sales",
                          value: AppFormatters.currency(todayTotal),
                          color: Colors.green,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // Cart summary
              BlocBuilder<CartBloc, CartState>(
                builder: (context, cartState) {
                  if (cartState.items.isEmpty) return const SizedBox();
                  return Card(
                    color: Colors.orange.shade50,
                    child: ListTile(
                      leading: const Icon(Icons.shopping_cart, color: Colors.orange),
                      title: Text('Cart: ${cartState.itemCount} item(s)'),
                      subtitle: Text(AppFormatters.currency(cartState.total)),
                      trailing: ElevatedButton(
                        onPressed: () => context.push('/cart'),
                        child: const Text('View'),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),
              const Text('Quick Actions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),

              // Action grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  _ActionCard(
                    icon: Icons.qr_code_scanner,
                    label: 'Scan & Bill',
                    color: Colors.blue,
                    onTap: () => context.push('/scan'),
                  ),
                  _ActionCard(
                    icon: Icons.shopping_cart,
                    label: 'View Cart',
                    color: Colors.orange,
                    onTap: () => context.push('/cart'),
                  ),
                  _ActionCard(
                    icon: Icons.history,
                    label: 'Bill History',
                    color: Colors.purple,
                    onTap: () => context.push('/bills'),
                  ),
                  _ActionCard(
                    icon: Icons.inventory_2,
                    label: 'Products',
                    color: Colors.teal,
                    onTap: () => context.push('/products'),
                  ),
                ],
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/scan'),
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Scan'),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard(
      {required this.icon,
      required this.title,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18, color: color)),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

