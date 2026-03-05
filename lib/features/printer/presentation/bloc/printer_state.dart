import 'package:equatable/equatable.dart';

class BluetoothDevice extends Equatable {
  final String name;
  final String address;
  const BluetoothDevice({required this.name, required this.address});

  @override
  List<Object?> get props => [address];
}

abstract class PrinterState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PrinterInitial extends PrinterState {}

class PrinterScanning extends PrinterState {}

class PrinterDevicesFound extends PrinterState {
  final List<BluetoothDevice> devices;
  PrinterDevicesFound(this.devices);

  @override
  List<Object?> get props => [devices];
}

class PrinterConnecting extends PrinterState {
  final String address;
  PrinterConnecting(this.address);

  @override
  List<Object?> get props => [address];
}

class PrinterConnected extends PrinterState {
  final String address;
  final String name;
  PrinterConnected({required this.address, required this.name});

  @override
  List<Object?> get props => [address];
}

class PrinterPrinting extends PrinterState {}

class PrinterSuccess extends PrinterState {}

class PrinterError extends PrinterState {
  final String message;
  PrinterError(this.message);

  @override
  List<Object?> get props => [message];
}
