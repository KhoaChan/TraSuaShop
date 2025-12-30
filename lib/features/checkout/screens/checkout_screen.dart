import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/controllers/order_controller.dart';
import 'package:milktea_shop/features/checkout/widgets/address_card.dart';
import 'package:milktea_shop/features/checkout/widgets/order_summary_card.dart'; // Đảm bảo file này đã sửa code như mục 1
import 'package:milktea_shop/features/checkout/widgets/payment_method_card.dart';
import 'package:milktea_shop/features/checkout/widgets/checkout_bottom_bar.dart';
import 'package:milktea_shop/features/checkout/widgets/checkout_product_list.dart';
import 'package:milktea_shop/controllers/address_controller.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();
    final OrderController orderController = Get.put(OrderController());
    final AddressController addressController = Get.put(AddressController());

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        // Bỏ const vì bên trong có widget Obx động
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            // 1. Địa chỉ
            _SectionTitle(title: 'Địa chỉ nhận hàng'),
            SizedBox(height: 8),
            AddressCard(),
            SizedBox(height: 24),

            // 2. Sản phẩm
            _SectionTitle(title: 'Sản phẩm đã chọn'),
            SizedBox(height: 8),
            CheckoutProductList(),
            SizedBox(height: 24),

            // 3. Phương thức thanh toán
            _SectionTitle(title: 'Phương thức thanh toán'),
            SizedBox(height: 8),
            PaymentMethodCard(),
            SizedBox(height: 24),

            // 4. Chi tiết thanh toán (Đã cập nhật logic hiển thị giảm giá)
            _SectionTitle(title: 'Chi tiết thanh toán'),
            SizedBox(height: 8),
            OrderSummaryCard(), // <--- Widget này sẽ hiển thị dòng giảm giá

            SizedBox(height: 100),
          ],
        ),
      ),

      // Thanh Bottom Bar
      bottomNavigationBar: Obx(() => CheckoutBottomBar(
            // totalPrice trong ShoppingController bây giờ là giá ĐÃ GIẢM
            totalAmount: shoppingController.totalPrice.value,

            onPlaceOrder: orderController.isLoading.value
                ? () {}
                : () => orderController.placeOrderProcess(),
          )),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
    );
  }
}
