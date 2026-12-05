import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final IconData icon;
  final String description;
  final String? imageUrl;
  final bool isAvailable;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.icon,
    this.description = "Fresh and delicious, delivered straight from REZEH to your doorstep.",
    this.imageUrl,
    this.isAvailable = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'category': category, 'price': price,
    'description': description, 'imageUrl': imageUrl, 'isAvailable': isAvailable,
  };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'], name: json['name'], category: json['category'],
      price: json['price'], description: json['description'],
      imageUrl: json['imageUrl'], isAvailable: json['isAvailable'] ?? true,
      icon: Icons.fastfood,
    );
  }
}
