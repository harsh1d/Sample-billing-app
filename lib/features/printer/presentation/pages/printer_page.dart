import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:billing_app/core/di/injection.dart';
import 'package:billing_app/features/bill/domain/entities/bill_entity.dart';
import 'package:billing_app/features/printer/presentation/bloc/printer_bloc.dart';
import 'package:billing_app/features/printer/presentation/bloc/printer_event.dart';
import 'package:billing_app/features/printer/presentation/bloc/printer_state.dart';

class PrinterPage extends StatelessWidget {
  final BillEntity? bill;
  const PrinterPage({super.key, this.bill});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrinterBloc>()..add(ScanPrintersEvent()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Bluetooth Printer')),
        body: BlocConsumer<PrinterBloc, PrinterState>(
          listener: (context, state) {
            if (state is PrinterSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Receipt printed successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            } else if (state is PrinterError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state is PrinterScanning)
                    const Center(child: CircularProgressIndicator()),

                  if (state is PrinterDevicesFound) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Paired Devices (${state.devices.length})',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: () =>
                              context.read<PrinterBloc>().add(ScanPrintersEvent()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (state.devices.isEmpty)
                      const Center(
                        child: Text('No paired Bluetooth printers found.\n'
                            'Please pair your printer in device Bluetooth settings.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey)),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: state.devices.length,
                          itemBuilder: (context, index) {
                            final device = state.devices[index];
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.print),
                                title: Text(device.name),
                                subtitle: Text(device.address),
                                trailing: ElevatedButton(
                                  onPressed: () => context
                                      .read<PrinterBloc>()
                                      .add(ConnectPrinterEvent(device.address)),
                                  child: const Text('Connect'),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],

                  if (state is PrinterConnecting)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Connecting...'),
                        ],
                      ),
                    ),

                  if (state is PrinterConnected) ...[
                    Card(
                      color: Colors.green.shade50,
                      child: ListTile(
                        leading: const Icon(Icons.check_circle, color: Colors.green),
                        title: const Text('Connected',
                            style: TextStyle(color: Colors.green)),
                        subtitle: Text(state.address),
                        trailing: TextButton(
                          onPressed: () => context
                              .read<PrinterBloc>()
                              .add(DisconnectPrinterEvent()),
                          child: const Text('Disconnect'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (bill != null)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => context
                              .read<PrinterBloc>()
                              .add(PrintReceiptEvent(bill!)),
                          icon: const Icon(Icons.print),
                          label: const Text('Print Receipt'),
                        ),
                      ),
                  ],

                  if (state is PrinterPrinting)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Printing receipt...'),
                        ],
                      ),
                    ),

                  if (state is PrinterSuccess)
                    const Center(
                      child: Column(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 64),
                          SizedBox(height: 12),
                          Text('Receipt printed!',
                              style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),

                  if (state is PrinterInitial)
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            context.read<PrinterBloc>().add(ScanPrintersEvent()),
                        icon: const Icon(Icons.bluetooth_searching),
                        label: const Text('Scan for Printers'),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
