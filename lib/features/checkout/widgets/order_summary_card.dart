import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/utils/app_textstyles.dart'; // Đảm bảo bạn có file này hoặc thay bằng TextStyle thường
import 'package:milktea_shop/utils/number_formatter.dart';

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Obx(() {
        // --- 1. LOGIC MỚI: LẤY TRỰC TIẾP TỪ CONTROLLER ---

        // Giá FINAL (Khách phải trả)
        double finalTotal = shoppingController.totalPrice.value;

        // Số tiền ĐƯỢC GIẢM (Lấy từ biến discountAmount trong controller)
        double discountAmount = shoppingController.discountAmount;

        // Tạm tính (Giá Gốc) = Giá Final + Giá Giảm
        double subTotal = finalTotal + discountAmount;

        return Column(
          children: [
            // Dòng 1: Tạm tính (Giá gốc)
            _buildSummaryRow(
                context, 'Tạm tính', NumberFormatter.formatPrice(subTotal)),

            const SizedBox(height: 8),

            // Dòng 2: Phí vận chuyển
            _buildSummaryRow(context, 'Phí vận chuyển', 'Miễn phí',
                isHighlight: true),

            const SizedBox(height: 8),

            // Dòng 3: Giảm giá (Chỉ hiện nếu có áp dụng Coupon)
            if (shoppingController.isCouponApplied.value) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Giảm giá ',
                        style: AppTextstyles.bodyLarge.copyWith(
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color),
                      ),
                      // Badge hiển thị mã CODE
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Text(
                          shoppingController.couponCode.value,
                          style: const TextStyle(
                              fontSize: 10,
                              color: Colors.red,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '-${NumberFormatter.formatPrice(discountAmount)}',
                    style: AppTextstyles.bodyLarge.copyWith(
                        color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),

            // Dòng 4: Tổng thanh toán
            _buildSummaryRow(context, 'Tổng thanh toán',
                NumberFormatter.formatPrice(finalTotal),
                isTotal: true),
          ],
        );
      }),
    );
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value,
      {bool isTotal = false, bool isHighlight = false}) {
    // Style cơ bản (Bạn có thể thay AppTextstyles bằng TextStyle thường nếu lỗi)
    final baseStyle = isTotal
        ? const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
        : const TextStyle(fontSize: 14);

    final defaultColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    Color valueColor = defaultColor;
    if (isTotal) {
      valueColor = Theme.of(context).primaryColor;
    } else if (isHighlight) {
      valueColor = Colors.green;
    }

    Color labelColor = isTotal ? Theme.of(context).primaryColor : defaultColor;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: baseStyle.copyWith(color: labelColor),
        ),
        Text(
          value,
          style: baseStyle.copyWith(
              color: valueColor, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
