import 'package:flutter/material.dart';
import '../models/category_model.dart';

class CategoryDummyData {
  static final List<CategoryModel> categories = [
    CategoryModel(
      id: 'cat-001',
      name: 'Sneakers',
      icon: Icons.directions_run,
      color: const Color(0xFF6B70B0),     // periwinkle
      productCount: 10,
    ),
    CategoryModel(
      id: 'cat-002',
      name: 'Running',
      icon: Icons.directions_walk,
      color: const Color(0xFF7DC8A0),     // soft mint
      productCount: 10,
    ),
    CategoryModel(
      id: 'cat-003',
      name: 'Formal',
      icon: Icons.business_center,
      color: const Color(0xFF84C8AC),     // soft mint teal
      productCount: 10,
    ),
    CategoryModel(
      id: 'cat-004',
      name: 'Basketball',
      icon: Icons.sports_basketball,
      color: const Color(0xFFF8C880),     // peach amber
      productCount: 0,
    ),
    CategoryModel(
      id: 'cat-005',
      name: 'Casual',
      icon: Icons.style,
      color: const Color(0xFFF4A8C4),     // bubblegum pink
      productCount: 0,
    ),
    CategoryModel(
      id: 'cat-006',
      name: 'Boots',
      icon: Icons.hiking,
      color: const Color(0xFFB0A0D0),     // soft lavender
      productCount: 0,
    ),
  ];

  static CategoryModel? findById(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  static Color colorFor(String categoryName) {
    final match = categories.where(
      (c) => c.name.toLowerCase() == categoryName.toLowerCase(),
    );
    return match.isEmpty ? const Color(0xFF6B70B0) : match.first.color;
  }

  static IconData iconFor(String categoryName) {
    final match = categories.where(
      (c) => c.name.toLowerCase() == categoryName.toLowerCase(),
    );
    return match.isEmpty ? Icons.category : match.first.icon;
  }
}
