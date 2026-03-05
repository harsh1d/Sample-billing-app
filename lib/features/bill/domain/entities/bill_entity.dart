import 'package:equatable/equatable.dart';

class BillItem extends Equatable {
  final String productId;
  final String productName;
  final double price;
  final int quantity;

  const BillItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

class BillEntity extends Equatable {
  final String id;
  final List<BillItem> items;
  final double subtotal;
  final double taxAmount;
  final double total;
  final DateTime createdAt;

  const BillEntity({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, createdAt];
}
