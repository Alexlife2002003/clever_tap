import 'package:flutter/material.dart';

// Product class representing each product
class Product {
  final String id;
  final String name;
  final String description;
  final IconData icon; // Use IconData instead of image URL
  final double price;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.price,
  });
}
