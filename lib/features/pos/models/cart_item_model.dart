class CartItem {
  final String id;
  final String productId;
  final String name;
  final double price;
  final int quantity;

  const CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        id: id,
        productId: productId,
        name: name,
        price: price,
        quantity: quantity ?? this.quantity,
      );
}
