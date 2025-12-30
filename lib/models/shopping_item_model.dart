// lib/models/shopping_item_model.dart
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/models/item_option.dart'; // Import OptionGroup

class ShoppingItemModel {
  final Product product;
  int quantity;
  List<OptionGroup> selectedOptions; // Danh sách Option
  String notes;
  double discountPercentage;

  ShoppingItemModel({
    required this.product,
    this.quantity = 1,
    this.selectedOptions = const [],
    this.notes = '',
    this.discountPercentage = 0,
  });
}
