import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';
import 'package:billing_app/features/product/domain/repositories/product_repository.dart';

class AddProduct {
  final ProductRepository _repository;
  AddProduct(this._repository);

  Future<Either<Failure, Unit>> call(ProductEntity product) =>
      _repository.addProduct(product);
}
