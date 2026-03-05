import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';
import 'package:billing_app/features/bill/domain/repositories/bill_repository.dart';

class SaveBill {
  final BillRepository _repository;
  SaveBill(this._repository);

  Future<Either<Failure, Unit>> call(BillEntity bill) => _repository.saveBill(bill);
}
