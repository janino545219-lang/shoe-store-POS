import 'package:flutter/material.dart';

class PosProduct {
  final String id;
  final String name;
  final double price;
  final String category;
  final IconData icon;
  final Color iconColor;

  const PosProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
    required this.iconColor,
  });
}

class PosProductData {
  static const List<PosProduct> products = [
    // ── Coffee (6) ──────────────────────────────────────────────
    PosProduct(id: 'pos-p01', name: 'Espresso',          price: 80,  category: 'Coffee',     icon: Icons.coffee,                       iconColor: Color(0xFF8878B8)), // deep lavender
    PosProduct(id: 'pos-p02', name: 'Americano',          price: 95,  category: 'Coffee',     icon: Icons.local_cafe,                   iconColor: Color(0xFF7878B0)), // periwinkle
    PosProduct(id: 'pos-p03', name: 'Cappuccino',         price: 115, category: 'Coffee',     icon: Icons.coffee_outlined,              iconColor: Color(0xFFF4A8C4)), // bubblegum pink
    PosProduct(id: 'pos-p04', name: 'Latte',              price: 120, category: 'Coffee',     icon: Icons.local_cafe_outlined,          iconColor: Color(0xFFF8C8A0)), // warm peach
    PosProduct(id: 'pos-p05', name: 'Mocha',              price: 125, category: 'Coffee',     icon: Icons.coffee,                       iconColor: Color(0xFF9880B8)), // soft purple
    PosProduct(id: 'pos-p06', name: 'Caramel Macchiato',  price: 145, category: 'Coffee',     icon: Icons.local_cafe,                   iconColor: Color(0xFFF8C880)), // honey peach

    // ── Non-Coffee (4) ──────────────────────────────────────────
    PosProduct(id: 'pos-p07', name: 'Matcha Latte',       price: 135, category: 'Non-Coffee', icon: Icons.emoji_food_beverage,          iconColor: Color(0xFF7DC8A0)), // soft mint
    PosProduct(id: 'pos-p08', name: 'Strawberry Frappé',  price: 150, category: 'Non-Coffee', icon: Icons.local_drink,                  iconColor: Color(0xFFF4A8C4)), // bubblegum pink
    PosProduct(id: 'pos-p09', name: 'Taro Milk Tea',      price: 130, category: 'Non-Coffee', icon: Icons.bubble_chart,                 iconColor: Color(0xFFC4A8D8)), // taro lavender
    PosProduct(id: 'pos-p10', name: 'Mango Smoothie',     price: 120, category: 'Non-Coffee', icon: Icons.local_drink,                  iconColor: Color(0xFFF8C880)), // peach amber

    // ── Tea (3) ─────────────────────────────────────────────────
    PosProduct(id: 'pos-p11', name: 'Classic Milk Tea',   price: 110, category: 'Tea',        icon: Icons.emoji_food_beverage_outlined, iconColor: Color(0xFFB0A8D0)), // soft lavender
    PosProduct(id: 'pos-p12', name: 'Wintermelon Tea',    price: 115, category: 'Tea',        icon: Icons.water_drop,                   iconColor: Color(0xFF84C8AC)), // mint teal
    PosProduct(id: 'pos-p13', name: 'Green Tea',          price: 100, category: 'Tea',        icon: Icons.eco,                          iconColor: Color(0xFF7DCFAB)), // soft mint green

    // ── Pastries (4) ────────────────────────────────────────────
    PosProduct(id: 'pos-p14', name: 'Croissant',          price: 75,  category: 'Pastries',   icon: Icons.bakery_dining,                iconColor: Color(0xFFF8C880)), // buttery peach
    PosProduct(id: 'pos-p15', name: 'Banana Bread',       price: 80,  category: 'Pastries',   icon: Icons.lunch_dining,                 iconColor: Color(0xFFF8E090)), // soft yellow
    PosProduct(id: 'pos-p16', name: 'Blueberry Muffin',   price: 85,  category: 'Pastries',   icon: Icons.cake_outlined,                iconColor: Color(0xFF90C8E8)), // sky blue
    PosProduct(id: 'pos-p17', name: 'Cinnamon Roll',      price: 95,  category: 'Pastries',   icon: Icons.bakery_dining,                iconColor: Color(0xFFF8B8A0)), // cinnamon peach

    // ── Desserts (3) ────────────────────────────────────────────
    PosProduct(id: 'pos-p18', name: 'Chocolate Cake',     price: 150, category: 'Desserts',   icon: Icons.cake,                         iconColor: Color(0xFF9880B8)), // deep lavender
    PosProduct(id: 'pos-p19', name: 'Cheesecake',         price: 160, category: 'Desserts',   icon: Icons.cake,                         iconColor: Color(0xFFF8E890)), // pale cream yellow
    PosProduct(id: 'pos-p20', name: 'Tiramisu',           price: 155, category: 'Desserts',   icon: Icons.coffee,                       iconColor: Color(0xFFB0A0C8)), // soft purple-lavender
  ];

  static const List<String> categories = [
    'All',
    'Coffee',
    'Non-Coffee',
    'Tea',
    'Pastries',
    'Desserts',
  ];

  static List<PosProduct> getByCategory(String category) {
    if (category == 'All') return products;
    return products.where((p) => p.category == category).toList();
  }

  static PosProduct? findById(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
