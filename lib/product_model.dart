import 'package:flutter/material.dart';
class Product {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final double price;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.price,
  });
}