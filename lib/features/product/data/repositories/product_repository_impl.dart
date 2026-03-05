import 'package:fpdart/fpdart.dart';
import 'package:hive/hive.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/product/data/models/product_model.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';
import 'package:billing_app/features/product/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final Box<ProductModel> _box;

  ProductRepositoryImpl(this._box);

  @override
  Either<Failure, List<ProductEntity>> getAllProducts() {
    try {
      final products = _box.values.map((m) => m.toEntity()).toList();
      return right(products);
    } catch (e) {
      return left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addProduct(ProductEntity product) async {
    try {
      final model = ProductModel.fromEntity(product);
      await _box.put(product.id, model);
      return right(unit);
    } catch (e) {
      return left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      await _box.delete(id);
      return right(unit);
    } catch (e) {
      return left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Either<Failure, ProductEntity> getProductByBarcode(String barcode) {
    try {
      final product = _box.values
          .where((m) => m.barcode == barcode)
          .map((m) => m.toEntity())
          .firstOrNull;
      if (product == null) {
        return left(const NotFoundFailure('Product not found for this barcode'));
      }
      return right(product);
    } catch (e) {
      return left(DatabaseFailure(e.toString()));
    }
  }
}
