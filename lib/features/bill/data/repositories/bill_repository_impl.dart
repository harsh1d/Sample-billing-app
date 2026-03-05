import 'package:fpdart/fpdart.dart';
import 'package:hive/hive.dart';
import 'package:billing_app/core/error/failures.dart';
import 'package:billing_app/features/bill/data/models/bill_model.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';
import 'package:billing_app/features/bill/domain/repositories/bill_repository.dart';

class BillRepositoryImpl implements BillRepository {
  final Box<BillModel> _box;

  BillRepositoryImpl(this._box);

  @override
  Future<Either<Failure, Unit>> saveBill(BillEntity bill) async {
    try {
      final model = BillModel.fromEntity(bill);
      await _box.put(bill.id, model);
      return right(unit);
    } catch (e) {
      return left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Either<Failure, List<BillEntity>> getAllBills() {
    try {
      final bills = _box.values
          .map((m) => m.toEntity())
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return right(bills);
    } catch (e) {
      return left(DatabaseFailure(e.toString()));
    }
  }
}
