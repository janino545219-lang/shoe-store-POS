class SaleItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;
}

class SaleModel {
  final String id;
  final String invoiceNumber;
  final DateTime date;
  final String cashier;
  final List<SaleItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double grandTotal;

  const SaleModel({
    required this.id,
    required this.invoiceNumber,
    required this.date,
    required this.cashier,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.grandTotal,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
