import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:milktea_shop/models/order_model.dart';
import 'package:milktea_shop/utils/number_formatter.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chi tiết đơn hàng"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Mã đơn hàng & Ngày đặt
            Text(
                "Mã đơn: #${order.id.substring(order.id.length - 6).toUpperCase()}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
                "Ngày đặt: ${DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt)}",
                style: const TextStyle(color: Colors.grey)),

            const SizedBox(height: 20),

            // 2. TIMELINE TRẠNG THÁI (Phần quan trọng nhất)
            _buildOrderTimeline(context, order.status),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 10),

            // 3. Thông tin giao hàng
            const Text("Địa chỉ nhận hàng",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${order.customerName} | ${order.customerPhone}",
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(order.customerAddress,
                          style: TextStyle(color: Colors.grey[700])),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),

            // 4. Danh sách sản phẩm
            const Text("Sản phẩm",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...order.items.map((item) => _buildItemRow(item)).toList(),

            const Divider(height: 30),

            // --- 5. TỔNG KẾT THANH TOÁN (ĐÃ SỬA: CÓ HIỂN THỊ GIẢM GIÁ) ---
            Column(
              children: [
                // A. Tạm tính (Giá gốc)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Tạm tính",
                        style: TextStyle(color: Colors.grey)),
                    Text(
                      NumberFormatter.formatPrice(order.totalAmount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // B. Giảm giá (Chỉ hiện nếu có)
                if (order.discountAmount > 0) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text("Giảm giá ",
                              style: TextStyle(color: Colors.grey)),
                          // Badge hiển thị mã Code
                          if (order.couponCode.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  border: Border.all(color: Colors.red),
                                  borderRadius: BorderRadius.circular(4)),
                              child: Text(
                                order.couponCode,
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold),
                              ),
                            )
                        ],
                      ),
                      Text(
                        "-${NumberFormatter.formatPrice(order.discountAmount)}",
                        style: const TextStyle(
                            color: Colors.green, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                ],

                // C. Tổng thanh toán thực tế (Final Amount)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Tổng tiền thanh toán",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(
                      // Nếu có finalAmount (đơn mới) thì dùng, không thì dùng totalAmount (đơn cũ)
                      NumberFormatter.formatPrice(order.finalAmount > 0
                          ? order.finalAmount
                          : order.totalAmount),
                      style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Widget hiển thị từng món
  Widget _buildItemRow(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8)),
            child: Text("${item.quantity}x",
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500)),
                if (item.options.isNotEmpty)
                  Text(item.options,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                if (item.notes.isNotEmpty)
                  Text("Note: ${item.notes}",
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                          fontStyle: FontStyle.italic)),
              ],
            ),
          ),
          Text(NumberFormatter.formatPrice(item.price * item.quantity),
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // Widget Timeline tự chế (Không cần cài thêm thư viện)
  Widget _buildOrderTimeline(BuildContext context, String currentStatus) {
    if (currentStatus == 'Cancelled') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.red[50], borderRadius: BorderRadius.circular(8)),
        child: const Row(
          children: [
            Icon(Icons.cancel, color: Colors.red),
            SizedBox(width: 10),
            Text("Đơn hàng đã bị hủy",
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }

    int currentStep = 0;
    if (currentStatus == 'Processing') currentStep = 1;
    if (currentStatus == 'Delivered') currentStep = 2;

    return Row(
      children: [
        _buildStep(context, 0, "Chờ duyệt", currentStep >= 0, isLast: false),
        _buildStep(context, 1, "Đang làm", currentStep >= 1, isLast: false),
        _buildStep(context, 2, "Đã giao", currentStep >= 2, isLast: true),
      ],
    );
  }

  Widget _buildStep(
      BuildContext context, int index, String title, bool isActive,
      {required bool isLast}) {
    final color = isActive ? Theme.of(context).primaryColor : Colors.grey[300];
    final textColor = isActive ? Theme.of(context).primaryColor : Colors.grey;

    return Expanded(
      child: Row(
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: color,
                child: const Icon(Icons.check, size: 14, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(title,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
            ],
          ),
          if (!isLast)
            Expanded(
              child: Container(
                height: 2,
                color: isActive
                    ? Theme.of(context).primaryColor
                    : Colors.grey[300],
                margin: const EdgeInsets.symmetric(
                    horizontal: 4, vertical: 10), // Căn chỉnh dòng kẻ
                transform: Matrix4.translationValues(
                    0, -10, 0), // Đẩy dòng kẻ lên ngang với hình tròn
              ),
            ),
        ],
      ),
    );
  }
}
