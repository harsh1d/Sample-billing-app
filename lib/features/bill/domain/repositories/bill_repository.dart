import 'package:fpdart/fpdart.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

abstract class BillRepository {
  Future<Either<Failure, Unit>> saveBill(BillEntity bill);
  Either<Failure, List<BillEntity>> getAllBills();
}
