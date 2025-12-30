import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/controllers/order_controller.dart';
import 'package:milktea_shop/features/checkout/widgets/address_card.dart';
import 'package:milktea_shop/features/checkout/widgets/order_summary_card.dart';
import 'package:milktea_shop/features/checkout/widgets/payment_method_card.dart';
import 'package:milktea_shop/features/checkout/widgets/checkout_bottom_bar.dart';
import 'package:milktea_shop/features/checkout/widgets/checkout_product_list.dart';
import 'package:milktea_shop/controllers/address_controller.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Tìm hoặc khởi tạo Controller
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();
    final OrderController orderController = Get.put(OrderController());

    final AddressController addressController = Get.put(AddressController());

    return Scaffold(
      backgroundColor: Colors.grey[50], // Màu nền xám nhẹ
      appBar: AppBar(
        title: const Text('Thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black, // Màu chữ/icon đen
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Địa chỉ nhận hàng (Widget đã tích hợp GPS)
            _SectionTitle(title: 'Địa chỉ nhận hàng'),
            SizedBox(height: 8),
            AddressCard(),
            SizedBox(height: 24),

            // 2. Danh sách sản phẩm
            _SectionTitle(title: 'Sản phẩm đã chọn'),
            SizedBox(height: 8),
            CheckoutProductList(),
            SizedBox(height: 24),

            // 3. Phương thức thanh toán
            _SectionTitle(title: 'Phương thức thanh toán'),
            SizedBox(height: 8),
            PaymentMethodCard(),
            SizedBox(height: 24),

            // 4. Chi tiết thanh toán (Tạm tính, phí ship, tổng cộng)
            _SectionTitle(title: 'Chi tiết thanh toán'),
            SizedBox(height: 8),
            OrderSummaryCard(),

            // Khoảng trống dưới cùng để không bị nút đặt hàng che mất
            SizedBox(height: 100),
          ],
        ),
      ),

      // Thanh Bottom Bar: Tổng tiền & Nút Đặt Hàng
      bottomNavigationBar: Obx(() => CheckoutBottomBar(
            totalAmount: shoppingController.totalPrice.value,
            // Gọi hàm xử lý logic bên OrderController
            onPlaceOrder: orderController.isLoading.value
                ? () {}
                : () => orderController.placeOrderProcess(),
          )),
    );
  }
}

// Widget tiện ích để hiển thị tiêu đề các mục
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
