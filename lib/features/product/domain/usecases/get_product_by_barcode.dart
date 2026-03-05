import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';
import 'package:billing_app/features/product/domain/repositories/product_repository.dart';

class GetProductByBarcode {
  final ProductRepository _repository;
  GetProductByBarcode(this._repository);

  Either<Failure, ProductEntity> call(String barcode) =>
      _repository.getProductByBarcode(barcode);
}
