import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/order_controller.dart';

class PaymentMethodCard extends StatelessWidget {
  const PaymentMethodCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final OrderController orderController = Get.find<OrderController>();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Obx(() => Column(
            children: [
              // 1. Tiền mặt
              RadioListTile<String>(
                value: 'COD',
                groupValue: orderController.paymentMethod.value,
                onChanged: (val) => orderController.setPaymentMethod(val!),
                title: const Text("Tiền mặt khi nhận hàng (COD)",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                secondary: const Icon(Icons.money, color: Colors.green),
                activeColor: Theme.of(context).primaryColor,
              ),

              const Divider(height: 1),

              // 2. Chuyển khoản ngân hàng (ĐÃ MỞ KHÓA)
              RadioListTile<String>(
                value: 'TRANSFER',
                groupValue: orderController.paymentMethod.value,
                onChanged: (val) {
                  orderController.setPaymentMethod(val!);
                  // Có thể hiện thông báo nhỏ
                  Get.snackbar(
                      "Thông báo", "Mã QR sẽ hiện ra sau khi bạn bấm Đặt hàng",
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 2));
                },
                title: const Text("Chuyển khoản ngân hàng (VietQR)",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    )),
                subtitle: const Text(
                  "Quét mã QR để thanh toán nhanh",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                secondary: const Icon(Icons.qr_code_2, color: Colors.blue),
                activeColor: Theme.of(context).primaryColor,
              ),
            ],
          )),
    );
  }
}
