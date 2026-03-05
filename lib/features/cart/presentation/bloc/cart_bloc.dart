import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:billing_app/features/cart/domain/entities/cart_item_entity.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartEmpty()) {
    on<AddToCartEvent>(_onAdd);
    on<RemoveFromCartEvent>(_onRemove);
    on<UpdateQuantityEvent>(_onUpdate);
    on<ClearCartEvent>(_onClear);
  }

  void _onAdd(AddToCartEvent event, Emitter<CartState> emit) {
    final items = List<CartItemEntity>.from(state.items);
    final idx = items.indexWhere((i) => i.product.id == event.product.id);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
    } else {
      items.add(CartItemEntity(product: event.product, quantity: 1));
    }
    emit(CartUpdated(items: items));
  }

  void _onRemove(RemoveFromCartEvent event, Emitter<CartState> emit) {
    final items = state.items.where((i) => i.product.id != event.productId).toList();
    emit(items.isEmpty ? const CartEmpty() : CartUpdated(items: items));
  }

  void _onUpdate(UpdateQuantityEvent event, Emitter<CartState> emit) {
    final items = List<CartItemEntity>.from(state.items);
    final idx = items.indexWhere((i) => i.product.id == event.productId);
    if (idx >= 0) {
      if (event.quantity <= 0) {
        items.removeAt(idx);
      } else {
        items[idx] = items[idx].copyWith(quantity: event.quantity);
      }
    }
    emit(items.isEmpty ? const CartEmpty() : CartUpdated(items: items));
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartEmpty());
  }
}
