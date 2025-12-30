import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/utils/app_textstyles.dart';
import 'package:milktea_shop/utils/number_formatter.dart';

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  // Hàm phụ trợ tính giá của các Options (Topping, Size...)
  double _calculateOptionPrice(List<dynamic> groups) {
    double total = 0;
    for (var group in groups) {
      for (var opt in group.options) {
        if (opt.isSelected) total += opt.price;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();

    return Obx(() {
      // Tính toán lại các chỉ số
      double totalOriginal = 0.0;
      double totalDiscount = 0.0;

      for (var item in shoppingController.shoppingItems) {
        // Giá gốc 1 ly = Giá Base + Giá Option (Topping, Size)
        double oneItemPrice =
            item.product.price + _calculateOptionPrice(item.selectedOptions);
        double itemTotal = oneItemPrice * item.quantity;

        totalOriginal += itemTotal;

        // Nếu có giảm giá trên item
        if (item.discountPercentage > 0) {
          totalDiscount += itemTotal * (item.discountPercentage / 100);
        }
      }

      // Nếu có giảm giá tổng (voucher) - Logic mở rộng sau này
      // totalDiscount += shoppingController.voucherDiscount.value;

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
        child: Column(
          children: [
            _buildSummaryRow(context, 'Tạm tính',
                NumberFormatter.formatPrice(totalOriginal)),
            const SizedBox(height: 8),
            _buildSummaryRow(context, 'Phí vận chuyển', 'Miễn phí',
                isHighlight: true),
            const SizedBox(height: 8),

            if (totalDiscount > 0)
              _buildSummaryRow(context, 'Giảm giá',
                  '-${NumberFormatter.formatPrice(totalDiscount)}',
                  isDiscount: true),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(),
            ),

            // Tổng tiền cuối cùng lấy từ Controller để đảm bảo đồng bộ
            _buildSummaryRow(
                context,
                'Tổng thanh toán',
                NumberFormatter.formatPrice(
                    shoppingController.totalPrice.value),
                isTotal: true),
          ],
        ),
      );
    });
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value,
      {bool isTotal = false,
      bool isDiscount = false,
      bool isHighlight = false}) {
    final textStyle = isTotal ? AppTextstyles.h3 : AppTextstyles.bodyLarge;

    final defaultColor = Theme.of(context).textTheme.bodyLarge!.color!;

    Color valueColor = defaultColor;
    if (isTotal) {
      valueColor = Theme.of(context).primaryColor;
    } else if (isDiscount) {
      valueColor = Colors.red;
    } else if (isHighlight) {
      valueColor = Colors.green;
    }

    Color labelColor = isTotal ? Theme.of(context).primaryColor : defaultColor;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          // FIX LỖI: Truyền labelColor thay vì null
          style: AppTextstyles.withColor(textStyle, labelColor),
        ),
        Text(
          value,
          // Value luôn có màu đã tính toán
          style: AppTextstyles.withColor(textStyle, valueColor),
        ),
      ],
    );
  }
}
