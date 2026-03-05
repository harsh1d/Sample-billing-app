import 'package:hive/hive.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

part 'bill_model.g.dart';

@HiveType(typeId: 1)
class BillItemModel {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String productName;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final int quantity;

  BillItemModel({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  factory BillItemModel.fromEntity(BillItem e) => BillItemModel(
        productId: e.productId,
        productName: e.productName,
        price: e.price,
        quantity: e.quantity,
      );

  BillItem toEntity() => BillItem(
        productId: productId,
        productName: productName,
        price: price,
        quantity: quantity,
      );
}

@HiveType(typeId: 2)
class BillModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final List<BillItemModel> items;

  @HiveField(2)
  final double subtotal;

  @HiveField(3)
  final double taxAmount;

  @HiveField(4)
  final double total;

  @HiveField(5)
  final DateTime createdAt;

  BillModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
    required this.createdAt,
  });

  factory BillModel.fromEntity(BillEntity e) => BillModel(
        id: e.id,
        items: e.items.map(BillItemModel.fromEntity).toList(),
        subtotal: e.subtotal,
        taxAmount: e.taxAmount,
        total: e.total,
        createdAt: e.createdAt,
      );

  BillEntity toEntity() => BillEntity(
        id: id,
        items: items.map((i) => i.toEntity()).toList(),
        subtotal: subtotal,
        taxAmount: taxAmount,
        total: total,
        createdAt: createdAt,
      );
}
