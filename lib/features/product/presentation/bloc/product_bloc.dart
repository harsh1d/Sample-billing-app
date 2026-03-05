import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:billing_app/features/product/domain/usecases/get_all_products.dart';
import 'package:billing_app/features/product/domain/usecases/add_product.dart';
import 'package:billing_app/features/product/domain/usecases/delete_product.dart';
import 'package:billing_app/features/product/domain/usecases/get_product_by_barcode.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetAllProducts getAllProducts;
  final AddProduct addProduct;
  final DeleteProduct deleteProduct;
  final GetProductByBarcode getProductByBarcode;

  ProductBloc({
    required this.getAllProducts,
    required this.addProduct,
    required this.deleteProduct,
    required this.getProductByBarcode,
  }) : super(ProductInitial()) {
    on<LoadProductsEvent>(_onLoad);
    on<AddProductEvent>(_onAdd);
    on<DeleteProductEvent>(_onDelete);
    on<SearchProductByBarcodeEvent>(_onSearchByBarcode);
  }

  void _onLoad(LoadProductsEvent event, Emitter<ProductState> emit) {
    emit(ProductLoading());
    getAllProducts().fold(
      (failure) => emit(ProductError(failure.message)),
      (products) => emit(ProductLoaded(products)),
    );
  }

  Future<void> _onAdd(AddProductEvent event, Emitter<ProductState> emit) async {
    final result = await addProduct(event.product);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (_) => add(LoadProductsEvent()),
    );
  }

  Future<void> _onDelete(DeleteProductEvent event, Emitter<ProductState> emit) async {
    final result = await deleteProduct(event.id);
    result.fold(
      (failure) => emit(ProductError(failure.message)),
      (_) => add(LoadProductsEvent()),
    );
  }

  void _onSearchByBarcode(
      SearchProductByBarcodeEvent event, Emitter<ProductState> emit) {
    getProductByBarcode(event.barcode).fold(
      (failure) => emit(ProductNotFound(event.barcode)),
      (product) => emit(ProductFound(product)),
    );
  }
}
