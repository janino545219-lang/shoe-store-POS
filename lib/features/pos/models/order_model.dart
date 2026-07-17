import 'package:flutter/material.dart';
import 'cart_item_model.dart';

enum OrderStatus {
  completed(label: 'Completed', color: Color(0xFF6DB890)),   // soft mint
  cancelled(label: 'Cancelled', color: Color(0xFFD46868)),   // soft coral
  refunded(label: 'Refunded', color: Color(0xFFE8A840));     // warm amber

  const OrderStatus({required this.label, required this.color});
  final String label;
  final Color color;
}

enum PaymentMethod {
  cash(label: 'Cash', icon: Icons.payments_rounded, color: Color(0xFF6DB890)),     // soft mint
  gcash(label: 'GCash', icon: Icons.phone_android_rounded, color: Color(0xFF70A4CC)), // soft sky blue
  maya(label: 'Maya', icon: Icons.credit_card_rounded, color: Color(0xFF88B8A0));  // soft sage

  const PaymentMethod({required this.label, required this.icon, required this.color});
  final String label;
  final IconData icon;
  final Color color;
}

enum DiscountType {
  none(label: 'No Discount', shortLabel: 'None', rate: 0.0),
  seniorCitizen(label: 'Senior Citizen', shortLabel: 'Senior', rate: 0.20),
  pwd(label: 'PWD', shortLabel: 'PWD', rate: 0.20),
  student(label: 'Student', shortLabel: 'Student', rate: 0.10);

  const DiscountType({required this.label, required this.shortLabel, required this.rate});
  final String label;
  final String shortLabel;
  final double rate;
}

class OrderModel {
  final String id;
  final String invoiceNumber;
  final String cashierName;
  final DateTime date;
  final List<CartItem> items;
  final double subtotal;
  final DiscountType discountType;
  final double discountAmount;
  final double tax;
  final double total;
  final PaymentMethod paymentMethod;
  final double amountPaid;
  final double changeAmount;
  final OrderStatus status;

  OrderModel({
    required this.id,
    required this.invoiceNumber,
    required this.cashierName,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.discountType,
    required this.discountAmount,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.amountPaid,
    required this.changeAmount,
    required this.status,
  });

  int get itemCount => items.fold(0, (s, i) => s + i.quantity);
}
