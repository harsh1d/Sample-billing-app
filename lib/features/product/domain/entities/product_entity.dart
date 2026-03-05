import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String barcode;
  final double price;
  final int stock;
  final String? category;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.barcode,
    required this.price,
    required this.stock,
    this.category,
  });

  @override
  List<Object?> get props => [id, name, barcode, price, stock, category];
}
