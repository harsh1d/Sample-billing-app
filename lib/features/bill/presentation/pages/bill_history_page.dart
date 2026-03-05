import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:billing_app/core/di/injection.dart';
import 'package:billing_app/core/utils/formatters.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_bloc.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_event.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_state.dart';

class BillHistoryPage extends StatelessWidget {
  const BillHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BillBloc>()..add(LoadBillsEvent()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Bill History')),
        body: BlocBuilder<BillBloc, BillState>(
          builder: (context, state) {
            if (state is BillLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is BillError) {
              return Center(child: Text(state.message));
            } else if (state is BillsLoaded) {
              if (state.bills.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No bills yet.', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.bills.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final bill = state.bills[index];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.receipt),
                      ),
                      title: Text('Bill #${bill.id.substring(0, 8).toUpperCase()}'),
                      subtitle: Text(AppFormatters.dateTime(bill.createdAt)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AppFormatters.currency(bill.total),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            '${bill.items.length} item(s)',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      onTap: () => context.push('/bills/${bill.id}', extra: bill),
                    ),
                  );
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
