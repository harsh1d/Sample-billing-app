import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:billing_app/core/utils/formatters.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';
import 'printer_event.dart';
import 'printer_state.dart';

class PrinterBloc extends Bloc<PrinterEvent, PrinterState> {
  PrinterBloc() : super(PrinterInitial()) {
    on<ScanPrintersEvent>(_onScan);
    on<ConnectPrinterEvent>(_onConnect);
    on<DisconnectPrinterEvent>(_onDisconnect);
    on<PrintReceiptEvent>(_onPrint);
  }

  Future<void> _onScan(ScanPrintersEvent event, Emitter<PrinterState> emit) async {
    emit(PrinterScanning());
    try {
      final paired = await PrintBluetoothThermal.pairedBluetooths;
      final devices = paired
          .map((d) => BluetoothDevice(name: d.name, address: d.macAdress))
          .toList();
      emit(PrinterDevicesFound(devices));
    } catch (e) {
      emit(PrinterError('Failed to scan: $e'));
    }
  }

  Future<void> _onConnect(
      ConnectPrinterEvent event, Emitter<PrinterState> emit) async {
    emit(PrinterConnecting(event.address));
    try {
      final connected = await PrintBluetoothThermal.connect(
          macPrinterAddress: event.address);
      if (connected) {
        emit(PrinterConnected(address: event.address, name: event.address));
      } else {
        emit(PrinterError('Could not connect to printer'));
      }
    } catch (e) {
      emit(PrinterError('Connection error: $e'));
    }
  }

  Future<void> _onDisconnect(
      DisconnectPrinterEvent event, Emitter<PrinterState> emit) async {
    await PrintBluetoothThermal.disconnect;
    emit(PrinterInitial());
  }

  Future<void> _onPrint(
      PrintReceiptEvent event, Emitter<PrinterState> emit) async {
    emit(PrinterPrinting());
    try {
      final ticket = _buildReceipt(event.bill);
      final result = await PrintBluetoothThermal.writeBytes(ticket);
      if (result) {
        emit(PrinterSuccess());
      } else {
        emit(PrinterError('Print failed. Is printer connected?'));
      }
    } catch (e) {
      emit(PrinterError('Print error: $e'));
    }
  }

  List<int> _buildReceipt(BillEntity bill) {
    final lines = <String>[
      '================================',
      '           MY SHOP              ',
      '================================',
      'Date: ${AppFormatters.dateTime(bill.createdAt)}',
      'Bill: #${bill.id.substring(0, 8).toUpperCase()}',
      '--------------------------------',
    ];
    for (final item in bill.items) {
      lines.add('${item.productName}');
      lines.add(
          '  ${item.quantity} x ${AppFormatters.currency(item.price)} = ${AppFormatters.currency(item.total)}');
    }
    lines.addAll([
      '--------------------------------',
      'Subtotal : ${AppFormatters.currency(bill.subtotal)}',
      'Tax(18%) : ${AppFormatters.currency(bill.taxAmount)}',
      '================================',
      'TOTAL    : ${AppFormatters.currency(bill.total)}',
      '================================',
      '       Thank you! Visit Again   ',
      '',
      '',
      '',
    ]);
    return lines.join('\n').codeUnits;
  }
}
