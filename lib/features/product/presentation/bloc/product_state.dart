import 'package:equatable/equatable.dart';
import 'package:billing_app/features/product/domain/entities/product_entity.dart';

abstract class ProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductEntity> products;
  ProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProductFound extends ProductState {
  final ProductEntity product;
  ProductFound(this.product);

  @override
  List<Object?> get props => [product];
}

class ProductNotFound extends ProductState {
  final String barcode;
  ProductNotFound(this.barcode);

  @override
  List<Object?> get props => [barcode];
}
