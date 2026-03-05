import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:billing_app/features/product/data/models/product_model.dart';
import 'package:billing_app/features/product/data/repositories/product_repository_impl.dart';
import 'package:billing_app/features/product/domain/repositories/product_repository.dart';
import 'package:billing_app/features/product/domain/usecases/get_all_products.dart';
import 'package:billing_app/features/product/domain/usecases/add_product.dart';
import 'package:billing_app/features/product/domain/usecases/delete_product.dart';
import 'package:billing_app/features/product/domain/usecases/get_product_by_barcode.dart';
import 'package:billing_app/features/product/presentation/bloc/product_bloc.dart';
import 'package:billing_app/features/bill/data/models/bill_model.dart';
import 'package:billing_app/features/bill/data/repositories/bill_repository_impl.dart';
import 'package:billing_app/features/bill/domain/repositories/bill_repository.dart';
import 'package:billing_app/features/bill/domain/usecases/save_bill.dart';
import 'package:billing_app/features/bill/domain/usecases/get_all_bills.dart';
import 'package:billing_app/features/bill/presentation/bloc/bill_bloc.dart';
import 'package:billing_app/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:billing_app/features/printer/presentation/bloc/printer_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Hive Boxes
  sl.registerLazySingleton<Box<ProductModel>>(() => Hive.box<ProductModel>('products'));
  sl.registerLazySingleton<Box<BillModel>>(() => Hive.box<BillModel>('bills'));

  // Repositories
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<BillRepository>(
    () => BillRepositoryImpl(sl()),
  );

  // Product UseCases
  sl.registerLazySingleton(() => GetAllProducts(sl()));
  sl.registerLazySingleton(() => AddProduct(sl()));
  sl.registerLazySingleton(() => DeleteProduct(sl()));
  sl.registerLazySingleton(() => GetProductByBarcode(sl()));

  // Bill UseCases
  sl.registerLazySingleton(() => SaveBill(sl()));
  sl.registerLazySingleton(() => GetAllBills(sl()));

  // BLoCs
  sl.registerFactory(() => ProductBloc(
        getAllProducts: sl(),
        addProduct: sl(),
        deleteProduct: sl(),
        getProductByBarcode: sl(),
      ));
  sl.registerLazySingleton(() => CartBloc());
  sl.registerFactory(() => BillBloc(saveBill: sl(), getAllBills: sl()));
  sl.registerFactory(() => PrinterBloc());
}
