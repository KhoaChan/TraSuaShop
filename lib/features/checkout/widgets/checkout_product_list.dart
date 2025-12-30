import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/utils/number_formatter.dart';

class CheckoutProductList extends StatelessWidget {
  const CheckoutProductList({super.key});

  @override
  Widget build(BuildContext context) {
    final ShoppingController controller = Get.find<ShoppingController>();

    return Obx(() {
      if (controller.shoppingItems.isEmpty) return const Text("Giỏ hàng trống");

      return Column(
        children: controller.shoppingItems.map((item) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                // Ảnh nhỏ
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.product.imageUrl.replaceAll('localhost', '10.0.2.2'),
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[200], width: 60, height: 60),
                  ),
                ),
                const SizedBox(width: 12),
                // Thông tin
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (item.selectedOptions.isNotEmpty)
                        Text(
                          controller.getOptionsString(
                              item.selectedOptions), // Hàm gom text topping
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("x${item.quantity}",
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            NumberFormatter.formatPrice(
                                item.product.price * item.quantity),
                            style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        }).toList(),
      );
    });
  }
}
