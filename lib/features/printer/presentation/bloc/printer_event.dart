import 'package:equatable/equatable.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';

abstract class PrinterEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ScanPrintersEvent extends PrinterEvent {}

class ConnectPrinterEvent extends PrinterEvent {
  final String address;
  ConnectPrinterEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class DisconnectPrinterEvent extends PrinterEvent {}

class PrintReceiptEvent extends PrinterEvent {
  final BillEntity bill;
  PrintReceiptEvent(this.bill);

  @override
  List<Object?> get props => [bill];
}
