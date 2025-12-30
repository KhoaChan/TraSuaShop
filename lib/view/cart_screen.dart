import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/models/shopping_item_model.dart';
import 'package:milktea_shop/utils/number_formatter.dart';
import 'package:milktea_shop/features/checkout/screens/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final ShoppingController shoppingController = Get.find<ShoppingController>();

  // Controller cho ô nhập liệu mã giảm giá
  final TextEditingController _couponController = TextEditingController();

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

  // --- 2. HÀM TÍNH GIÁ ĐƠN VỊ ---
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

  // --- 3. HÀM LẤY CHUỖI OPTION ---
  String _getOptionsString(ShoppingItemModel item) {
    List<String> details = [];
    for (var group in item.selectedOptions) {
      for (var option in group.options) {
        if (option.isSelected) {
          details.add(option.name);
        }
      }
    }
    return details.isEmpty ? "Mặc định" : details.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    // Đồng bộ text field nếu đã có mã áp dụng từ trước
    if (shoppingController.isCouponApplied.value) {
      _couponController.text = shoppingController.couponCode.value;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Giỏ hàng',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Obx(() {
        if (shoppingController.shoppingItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined,
                    size: 100, color: Colors.grey[300]),
                const SizedBox(height: 20),
                const Text(
                  'Giỏ hàng của bạn đang trống',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text("Tiếp tục mua sắm",
                      style: TextStyle(color: Colors.white)),
                )
              ],
            ),
          );
        }

        return Column(
          children: [
            // --- DANH SÁCH SẢN PHẨM ---
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: shoppingController.shoppingItems.length,
                separatorBuilder: (c, i) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = shoppingController.shoppingItems[index];
                  final unitPrice = _calculateItemOnePrice(item);

                  return Dismissible(
                    key: ObjectKey(item),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete,
                          color: Colors.white, size: 30),
                    ),
                    onDismissed: (direction) {
                      shoppingController.removeShoppingItem(item);
                      Get.snackbar(
                        'Đã xóa',
                        'Đã xóa ${item.product.name} khỏi giỏ',
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 1),
                        margin: const EdgeInsets.all(10),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Ảnh
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              fixImageUrl(item.product.imageUrl),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[200],
                                child: const Icon(Icons.fastfood,
                                    color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Thông tin
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.product.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => shoppingController
                                          .removeShoppingItem(item),
                                      child: const Icon(Icons.close,
                                          size: 18, color: Colors.grey),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _getOptionsString(item),
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 13),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      NumberFormatter.formatPrice(
                                          unitPrice * item.quantity),
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          InkWell(
                                            onTap: () => shoppingController
                                                .decreaseQuantity(item),
                                            child: const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 4),
                                              child:
                                                  Icon(Icons.remove, size: 18),
                                            ),
                                          ),
                                          Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          InkWell(
                                            onTap: () => shoppingController
                                                .increaseQuantity(item),
                                            child: const Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 4),
                                              child: Icon(Icons.add, size: 18),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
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
            ),

            // --- [MỚI] KHUNG NHẬP MÃ GIẢM GIÁ (COUPON) ---
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.confirmation_number_outlined,
                          color: Colors.orange),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          // Vô hiệu hóa nhập nếu đã áp dụng mã
                          readOnly: shoppingController.isCouponApplied.value,
                          decoration: const InputDecoration(
                            hintText: "Nhập mã giảm giá (VD: SALE50)",
                            border: InputBorder.none,
                            hintStyle: TextStyle(fontSize: 14),
                          ),
                        ),
                      ),

                      // Nút Áp dụng / Xóa
                      if (shoppingController.isCouponApplied.value)
                        TextButton(
                          onPressed: () {
                            shoppingController.removeCoupon();
                            _couponController.clear();
                          },
                          child: const Text("Xóa",
                              style: TextStyle(color: Colors.red)),
                        )
                      else
                        ElevatedButton(
                          onPressed: () {
                            if (_couponController.text.isNotEmpty) {
                              shoppingController
                                  .applyCoupon(_couponController.text);
                            } else {
                              Get.snackbar("Thông báo", "Vui lòng nhập mã",
                                  snackPosition: SnackPosition.TOP,
                                  duration: const Duration(seconds: 1));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              minimumSize: const Size(60, 30),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12)),
                          child: const Text("Áp dụng",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 12)),
                        )
                    ],
                  ),

                  // Hiển thị số tiền được giảm
                  if (shoppingController.isCouponApplied.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, top: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              "Ưu đãi (${shoppingController.discountPercent.value}%):",
                              style: const TextStyle(
                                  color: Colors.green, fontSize: 13)),
                          Text(
                              "-${NumberFormatter.formatPrice(shoppingController.discountAmount)}",
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                        ],
                      ),
                    )
                ],
              ),
            ),

            // --- THANH TOÁN FOOTER ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  )
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Tổng thanh toán:",
                          style: TextStyle(fontSize: 16, color: Colors.grey)),
                      // Tổng này là đã trừ mã giảm giá (do getter totalPrice trong controller đã xử lý)
                      Text(
                        NumberFormatter.formatPrice(
                            shoppingController.totalPrice.value),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.to(() => const CheckoutScreen());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                      ),
                      child: const Text(
                        'TIẾN HÀNH ĐẶT HÀNG',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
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
