import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/product/domain/repositories/product_repository.dart';

class DeleteProduct {
  final ProductRepository _repository;
  DeleteProduct(this._repository);

  Future<Either<Failure, Unit>> call(String id) => _repository.deleteProduct(id);
}
