import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:milktea_shop/controllers/user_controller.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  final UserController userController = Get.find<UserController>();
  final OrderService _orderService = OrderService();
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  // Format tiền tệ Việt Nam
  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final orders =
          await _orderService.fetchOrders(userController.token.value);
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (e) {
      print("Lỗi tải đơn: $e");
      if (context.mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(String orderId, String newStatus) async {
    bool success = await _orderService.updateOrderStatus(
        orderId, newStatus, userController.token.value);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Đã chuyển trạng thái: $newStatus")));
      _loadOrders(); // Tải lại để cập nhật giao diện
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lỗi cập nhật trạng thái!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Quản lý Đơn hàng"),
          bottom: const TabBar(
            labelColor: Colors.redAccent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.redAccent,
            tabs: [
              Tab(text: "Mới (Pending)"),
              Tab(text: "Đang làm/Giao"),
              Tab(text: "Lịch sử"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Đơn mới chờ duyệt
            _buildOrderList(["Pending"]),

            // Tab 2: Đơn đang pha chế hoặc đang giao
            _buildOrderList(["Processing"]),

            // Tab 3: Đơn đã hủy hoặc hoàn thành
            _buildOrderList(["Cancelled", "Delivered"]),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(List<String> statusFilters) {
    // Lọc đơn hàng theo status
    final filteredOrders =
        _orders.where((order) => statusFilters.contains(order.status)).toList();

    if (filteredOrders.isEmpty) {
      return Center(
          child: Text("Không có đơn hàng nào",
              style: TextStyle(color: Colors.grey[400])));
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          final order = filteredOrders[index];
          // Logic hiển thị giá: Nếu có finalAmount (>0) thì dùng, không thì dùng totalAmount
          double displayTotal =
              order.finalAmount > 0 ? order.finalAmount : order.totalAmount;

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Header: Thời gian & Tổng tiền (ĐÃ SỬA) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment:
                        CrossAxisAlignment.start, // Căn trên cùng
                    children: [
                      Text(
                        DateFormat('dd/MM HH:mm').format(order.createdAt),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.grey),
                      ),

                      // Cột hiển thị giá tiền
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // 1. Nếu có giảm giá -> Hiện giá gốc gạch ngang
                          if (order.discountAmount > 0)
                            Text(
                              currencyFormat.format(order.totalAmount),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),

                          // 2. Giá thực thu (Màu đỏ đậm)
                          Text(
                            currencyFormat.format(displayTotal),
                            style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 18),
                          ),

                          // 3. Badge Coupon (Nếu có)
                          if (order.couponCode.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                border: Border.all(color: Colors.red),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                order.couponCode,
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(),

                  // --- Thông tin khách hàng ---
                  Text("👤 ${order.customerName} - ${order.customerPhone}",
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  Text("📍 ${order.customerAddress}",
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  if (order.notes.isNotEmpty)
                    Text("📝 Note: ${order.notes}",
                        style: const TextStyle(
                            color: Colors.orange, fontStyle: FontStyle.italic)),

                  const SizedBox(height: 10),
                  const Text("Đồ uống:",
                      style: TextStyle(fontWeight: FontWeight.bold)),

                  // --- Danh sách món ---
                  ...order.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 10, top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("• ${item.productName} x${item.quantity}",
                              style: const TextStyle(fontSize: 16)),

                          // Kiểm tra nếu có option thì hiển thị
                          if (item.options.isNotEmpty)
                            Text("   + ${item.options}",
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 15),

                  // --- Nút bấm hành động (Tùy theo Status) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Nếu đơn đang Pending -> Hiện nút Nhận & Hủy
                      if (order.status == 'Pending') ...[
                        OutlinedButton(
                          onPressed: () => _updateStatus(order.id, "Cancelled"),
                          style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red),
                          child: const Text("Từ chối"),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () =>
                              _updateStatus(order.id, "Processing"),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          child: const Text("Nhận đơn",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],

                      // Nếu đơn đang Processing (Đang làm) -> Hiện nút Giao hàng
                      if (order.status == 'Processing')
                        ElevatedButton.icon(
                          onPressed: () => _updateStatus(order.id, "Delivered"),
                          icon: const Icon(Icons.delivery_dining,
                              color: Colors.white),
                          label: const Text("Bắt đầu giao",
                              style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue),
                        ),

                      // Nếu đơn đã Delivered (Đang giao/Hoàn thành) -> Chỉ hiện trạng thái
                      if (order.status == 'Delivered')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(20)),
                          child: const Text("Đã giao hàng",
                              style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold)),
                        )
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
