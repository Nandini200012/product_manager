import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get subtotal => product.discountedPrice * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  @override
  List<Object?> get props => [product, quantity];
}

class CartState extends Equatable {
  const CartState({this.itemsById = const {}});

  final Map<int, CartItem> itemsById;

  List<CartItem> get items => itemsById.values.toList(growable: false);

  int get totalItems =>
      itemsById.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      itemsById.values.fold(0.0, (sum, item) => sum + item.subtotal);

  int quantityFor(int productId) => itemsById[productId]?.quantity ?? 0;

  @override
  List<Object?> get props => [itemsById];
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addToCart(Product product, {int quantity = 1}) {
    final updated = Map<int, CartItem>.from(state.itemsById);
    final existing = updated[product.id];
    final nextQty = (existing?.quantity ?? 0) + quantity;
    updated[product.id] = CartItem(product: product, quantity: nextQty);
    emit(CartState(itemsById: updated));
  }

  void removeFromCart(int productId) {
    if (!state.itemsById.containsKey(productId)) return;
    final updated = Map<int, CartItem>.from(state.itemsById)..remove(productId);
    emit(CartState(itemsById: updated));
  }

  void clear() {
    if (state.itemsById.isEmpty) return;
    emit(const CartState());
  }
}
