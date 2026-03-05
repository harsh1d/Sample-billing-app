import 'package:equatable/equatable.dart';
import 'package:billing_app/features/cart/domain/entities/cart_item_entity.dart';

abstract class CartState extends Equatable {
  final List<CartItemEntity> items;
  final double taxRate;

  const CartState({required this.items, this.taxRate = 0.18});

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  double get taxAmount => subtotal * taxRate;
  double get total => subtotal + taxAmount;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  @override
  List<Object?> get props => [items, taxRate];
}

class CartEmpty extends CartState {
  const CartEmpty() : super(items: const []);
}

class CartUpdated extends CartState {
  const CartUpdated({required super.items, super.taxRate});
}
