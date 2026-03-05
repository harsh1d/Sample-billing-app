import 'package:hive/hive.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String barcode;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final int stock;

  @HiveField(5)
  final String? category;

  ProductModel({
    required this.id,
    required this.name,
    required this.barcode,
    required this.price,
    required this.stock,
    this.category,
  });

  factory ProductModel.fromEntity(ProductEntity entity) => ProductModel(
        id: entity.id,
        name: entity.name,
        barcode: entity.barcode,
        price: entity.price,
        stock: entity.stock,
        category: entity.category,
      );

  ProductEntity toEntity() => ProductEntity(
        id: id,
        name: name,
        barcode: barcode,
        price: price,
        stock: stock,
        category: category,
      );
}
