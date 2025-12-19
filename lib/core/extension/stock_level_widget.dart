import 'package:flutter/material.dart';

extension StockLevelWidget on int {
  Text getStockLevel() {
    return Text(
      _getStockLevel(this),
      style: TextStyle(
        color: _getStockLevelColor(this),
        fontWeight: FontWeight.bold, 
      ),
    );
  }
}

String _getStockLevel(int value) {
  if (value > 10) {
    return "In Stock";
  } else if (value > 0) {
    return "Low Stock";
  } else {
    return "Out of Stock";
  }
}

Color _getStockLevelColor(int value) {
  if (value > 10) {
    return Colors.green; // Green for "In Stock"
  } else if (value > 0) {
    return Colors.orange; // Orange for "Low Stock"
  } else {
    return Colors.red; // Red for "Out of Stock"
  }
}
