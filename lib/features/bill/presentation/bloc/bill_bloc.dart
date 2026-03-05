import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:billing_app/features/bill/domain/usecases/save_bill.dart';
import 'package:billing_app/features/bill/domain/usecases/get_all_bills.dart';
import 'bill_event.dart';
import 'bill_state.dart';

class BillBloc extends Bloc<BillEvent, BillState> {
  final SaveBill saveBill;
  final GetAllBills getAllBills;

  BillBloc({required this.saveBill, required this.getAllBills})
      : super(BillInitial()) {
    on<SaveBillEvent>(_onSave);
    on<LoadBillsEvent>(_onLoad);
  }

  Future<void> _onSave(SaveBillEvent event, Emitter<BillState> emit) async {
    emit(BillLoading());
    final result = await saveBill(event.bill);
    result.fold(
      (failure) => emit(BillError(failure.message)),
      (_) => emit(BillSaved(event.bill)),
    );
  }

  void _onLoad(LoadBillsEvent event, Emitter<BillState> emit) {
    emit(BillLoading());
    getAllBills().fold(
      (failure) => emit(BillError(failure.message)),
      (bills) => emit(BillsLoaded(bills)),
    );
  }
}
