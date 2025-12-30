import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/models/shopping_item_model.dart'; // Import Model
import 'package:milktea_shop/utils/number_formatter.dart';
import 'package:milktea_shop/features/checkout/screens/checkout_screen.dart'; // Đảm bảo đúng đường dẫn

class CartScreen extends StatelessWidget {
  final ShoppingController shoppingController = Get.find<ShoppingController>();

  CartScreen({super.key});

  // --- 1. HÀM XỬ LÝ ẢNH ---
  String fixImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.contains('localhost')) {
      return url.replaceAll('localhost', '10.0.2.2');
    }
    if (!url.startsWith('http')) {
      if (url.startsWith('/')) {
        return 'http://10.0.2.2:5001$url';
      }
      return 'http://10.0.2.2:5001/$url';
    }
    return url;
  }

  // --- 2. WIDGET HIỂN THỊ ẢNH ---
  Widget _buildImage(String rawUrl) {
    final String finalUrl = fixImageUrl(rawUrl);
    if (finalUrl.isEmpty) {
      return const Icon(Icons.image_not_supported,
          color: Colors.grey, size: 40);
    }
    if (finalUrl.startsWith('http')) {
      return Image.network(
        finalUrl,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.broken_image, color: Colors.grey, size: 40),
      );
    }
    return Image.asset(finalUrl, width: 60, height: 60, fit: BoxFit.cover);
  }

  // --- 3. HÀM TÍNH GIÁ 1 SẢN PHẨM (GỐC + OPTION) ---
  double _calculateItemOnePrice(ShoppingItemModel item) {
    double totalOptionPrice = 0;
    for (var group in item.selectedOptions) {
      for (var option in group.options) {
        if (option.isSelected) {
          totalOptionPrice += option.price;
        }
      }
    }
    return item.product.price + totalOptionPrice;
  }

  // --- 4. HÀM LẤY CHUỖI OPTION (Size L, 50% Đường...) ---
  String _getOptionsString(ShoppingItemModel item) {
    List<String> details = [];
    for (var group in item.selectedOptions) {
      for (var option in group.options) {
        if (option.isSelected) {
          details.add(option.name);
        }
      }
    }
    if (details.isEmpty) return "Mặc định";
    return details.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (shoppingController.shoppingItems.isEmpty) {
          return const Center(
            child: Text(
              'Giỏ hàng của bạn đang trống',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return Column(
          children: [
            // Danh sách sản phẩm
            Expanded(
              child: ListView.builder(
                itemCount: shoppingController.shoppingItems.length,
                itemBuilder: (context, index) {
                  final item = shoppingController.shoppingItems[index];
                  // Tính giá đơn vị (Đã cộng topping)
                  final unitPrice = _calculateItemOnePrice(item);

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Ảnh
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildImage(item.product.imageUrl),
                          ),
                          const SizedBox(width: 10),

                          // Thông tin chi tiết
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                  overflow: TextOverflow.ellipsis,
                                ),

                                // --- HIỂN THỊ OPTIONS (Mới) ---
                                Text(
                                  _getOptionsString(item),
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 13),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),

                                // --- HIỂN THỊ GIÁ ĐÚNG (Mới) ---
                                Text(
                                  NumberFormatter.formatPrice(unitPrice *
                                      item.quantity), // Giá tổng của line này
                                  style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),

                          // Cụm nút hành động
                          Row(
                            children: [
                              IconButton(
                                onPressed: () =>
                                    shoppingController.decreaseQuantity(item),
                                icon: const Icon(Icons.remove_circle_outline),
                                constraints:
                                    const BoxConstraints(), // Thu gọn padding
                              ),
                              Text('${item.quantity}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              IconButton(
                                // SỬA LỖI: Dùng increaseQuantity thay vì addToShopping(product)
                                onPressed: () =>
                                    shoppingController.increaseQuantity(item),
                                icon: const Icon(Icons.add_circle_outline),
                                constraints: const BoxConstraints(),
                              ),
                              IconButton(
                                onPressed: () {
                                  shoppingController.removeShoppingItem(item);
                                  // Xóa snackbar cũ tránh spam
                                  if (Get.isSnackbarOpen)
                                    Get.closeCurrentSnackbar();
                                  Get.snackbar(
                                      'Đã xóa', 'Đã xóa sản phẩm khỏi giỏ',
                                      snackPosition: SnackPosition.TOP,
                                      duration: const Duration(seconds: 1));
                                },
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent, size: 20),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Tổng tiền + nút thanh toán
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, -5))
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Tổng cộng:",
                              style: TextStyle(color: Colors.grey)),
                          Text(
                            NumberFormatter.formatPrice(
                                shoppingController.totalPrice.value),
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor),
                          ),
                        ],
                      )),
                  ElevatedButton.icon(
                    onPressed: () => Get.to(() => const CheckoutScreen()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.payment, color: Colors.white),
                    label: const Text('Thanh toán',
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
