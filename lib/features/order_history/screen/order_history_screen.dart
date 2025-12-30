import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:milktea_shop/controllers/order_controller.dart';
import 'package:milktea_shop/features/order_detail/screen/order_detail_screen.dart';
import 'package:milktea_shop/models/order_model.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final OrderController _orderController = Get.put(OrderController());

  @override
  void initState() {
    super.initState();
    _orderController.fetchMyOrders();
  }

  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Processing':
        return Colors.blue;
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'Pending':
        return 'Chờ xác nhận';
      case 'Processing':
        return 'Đang thực hiện';
      case 'Delivered':
        return 'Đã giao hàng';
      case 'Cancelled':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch sử đơn hàng"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _orderController.fetchMyOrders(),
          )
        ],
      ),
      body: Obx(() {
        if (_orderController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_orderController.myOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 80, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text("Bạn chưa có đơn hàng nào",
                    style: TextStyle(fontSize: 16, color: Colors.grey)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => await _orderController.fetchMyOrders(),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _orderController.myOrders.length,
            itemBuilder: (context, index) {
              final order = _orderController.myOrders[index];
              return _buildOrderItem(order);
            },
          ),
        );
      }),
    );
  }

  Widget _buildOrderItem(OrderModel order) {
    // Xác định giá hiển thị: Nếu có finalAmount (>0) thì dùng, không thì dùng totalAmount
    double displayTotal =
        order.finalAmount > 0 ? order.finalAmount : order.totalAmount;

    return GestureDetector(
      onTap: () {
        Get.to(() => OrderDetailScreen(order: order));
      },
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER: Ngày giờ + Trạng thái
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color:
                              _getStatusColor(order.status).withOpacity(0.5)),
                    ),
                    child: Text(
                      _getStatusText(order.status),
                      style: TextStyle(
                        color: _getStatusColor(order.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 16),

              // DANH SÁCH MÓN (Chỉ hiện tóm tắt)
              ...order.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${item.quantity}x",
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.productName,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w500)),
                            if (item.options.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  item.options,
                                  style: TextStyle(
                                      color: Colors.grey[700], fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow
                                      .ellipsis, // Cắt bớt nếu quá dài
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Giá từng món (Giữ nguyên giá gốc món đó)
                      Text(
                        currencyFormat.format(item.price * item.quantity),
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                );
              }).toList(),

              const Divider(height: 16),

              // TỔNG CỘNG (ĐÃ SỬA: HIỂN THỊ GIÁ THỰC TẾ)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Tổng cộng:",
                      style: TextStyle(fontWeight: FontWeight.w500)),

                  // Cột hiển thị giá
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 1. Nếu có giảm giá -> Hiện giá gốc bị gạch ngang
                      if (order.discountAmount > 0)
                        Text(
                          currencyFormat.format(order.totalAmount),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),

                      // 2. Giá thực trả (Final)
                      Text(
                        currencyFormat.format(displayTotal),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
