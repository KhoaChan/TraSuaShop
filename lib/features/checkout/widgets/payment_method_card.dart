import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/order_controller.dart';
import 'package:milktea_shop/utils/app_textstyles.dart';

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
              // 1. Tiền mặt (Vẫn chọn bình thường)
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

              // 2. Chuyển khoản / Ví điện tử (ĐÃ BỊ VÔ HIỆU HÓA)
              RadioListTile<String>(
                value: 'TRANSFER',
                groupValue: orderController.paymentMethod.value,
                // --- FIX: Set null để disable nút này ---
                onChanged: null,
                // ----------------------------------------
                title: Text("Chuyển khoản / Ví điện tử",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      // Làm mờ chữ đi cho giống trạng thái disabled
                      color: isDark ? Colors.grey[600] : Colors.grey[400],
                    )),
                subtitle: const Text(
                  "ZaloPay, Momo (Tính năng sắp ra mắt)",
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12),
                ),
                // Icon màu xám
                secondary: const Icon(Icons.qr_code, color: Colors.grey),
                activeColor: Theme.of(context).primaryColor,
              ),
            ],
          )),
    );
  }
}
