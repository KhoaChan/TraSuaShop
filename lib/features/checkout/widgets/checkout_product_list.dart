import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/utils/number_formatter.dart'; // Giả sử bạn có file này

class CheckoutProductList extends StatelessWidget {
  const CheckoutProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();

    return Obx(() {
      if (shoppingController.shoppingItems.isEmpty) {
        return const Center(child: Text('Giỏ hàng trống'));
      }

      return Column(
        children: List.generate(
          shoppingController.shoppingItems.length,
          (index) {
            final item = shoppingController.shoppingItems[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Ảnh sản phẩm
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.product.imageUrl.isNotEmpty
                          ? Image.network(
                              item.product.imageUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[200],
                                child: const Icon(Icons.image_not_supported),
                              ),
                            )
                          : Container(
                              width: 80, height: 80, color: Colors.grey[200]),
                    ),
                    const SizedBox(width: 12),

                    // 2. Thông tin chi tiết
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.product.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(
                            'Giá: ${item.product.price.toStringAsFixed(0)} đ',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text('Số lượng: ${item.quantity}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),

                          // Options
                          if (item.selectedOptions.isNotEmpty)
                            ...item.selectedOptions.map((group) {
                              final selectedOptions = group.options
                                  .where((opt) => opt.isSelected)
                                  .toList();
                              if (selectedOptions.isEmpty)
                                return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${group.title}: ${selectedOptions.map((e) => e.name).join(', ')}',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.orange),
                                ),
                              );
                            }),

                          // Notes
                          if (item.notes.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('Ghi chú: ${item.notes}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.purple,
                                      fontStyle: FontStyle.italic)),
                            ),

                          const SizedBox(height: 4),
                          Text(
                            'Tổng: ${(item.product.price * item.quantity).toStringAsFixed(0)} đ',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
