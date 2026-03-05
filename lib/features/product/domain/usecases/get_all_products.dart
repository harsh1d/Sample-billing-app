import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';
import 'package:billing_app/features/product/domain/repositories/product_repository.dart';

class GetAllProducts {
  final ProductRepository _repository;
  GetAllProducts(this._repository);

  Either<Failure, List<ProductEntity>> call() => _repository.getAllProducts();
}
