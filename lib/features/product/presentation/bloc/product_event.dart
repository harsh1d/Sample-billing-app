import 'package:equatable/equatable.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';

abstract class ProductEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProductsEvent extends ProductEvent {}

class AddProductEvent extends ProductEvent {
  final ProductEntity product;
  AddProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}

class DeleteProductEvent extends ProductEvent {
  final String id;
  DeleteProductEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class SearchProductByBarcodeEvent extends ProductEvent {
  final String barcode;
  SearchProductByBarcodeEvent(this.barcode);

  @override
  List<Object?> get props => [barcode];
}
