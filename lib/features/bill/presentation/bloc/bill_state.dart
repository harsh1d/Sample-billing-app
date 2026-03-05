import 'package:equatable/equatable.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

abstract class BillState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BillInitial extends BillState {}

class BillLoading extends BillState {}

class BillSaved extends BillState {
  final BillEntity bill;
  BillSaved(this.bill);

  @override
  List<Object?> get props => [bill];
}

class BillsLoaded extends BillState {
  final List<BillEntity> bills;
  BillsLoaded(this.bills);

  @override
  List<Object?> get props => [bills];
}

class BillError extends BillState {
  final String message;
  BillError(this.message);

  @override
  List<Object?> get props => [message];
}
