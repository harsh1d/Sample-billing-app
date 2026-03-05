import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';

abstract class ProductRepository {
  Either<Failure, List<ProductEntity>> getAllProducts();
  Future<Either<Failure, Unit>> addProduct(ProductEntity product);
  Future<Either<Failure, Unit>> deleteProduct(String id);
  Either<Failure, ProductEntity> getProductByBarcode(String barcode);
}
