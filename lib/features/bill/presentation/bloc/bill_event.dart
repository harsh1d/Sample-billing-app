import 'package:equatable/equatable.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

abstract class BillEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SaveBillEvent extends BillEvent {
  final BillEntity bill;
  SaveBillEvent(this.bill);

  @override
  List<Object?> get props => [bill];
}

class LoadBillsEvent extends BillEvent {}
