import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// Import Models
import 'package:milktea_shop/models/shopping_item_model.dart';
import 'package:milktea_shop/models/order_model.dart';

// Import Controllers
import 'package:milktea_shop/controllers/user_controller.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/controllers/address_controller.dart';

// Import Screens (Cập nhật đúng đường dẫn file của bạn)
import 'package:milktea_shop/features/order%20confirmation/screens/order_confirmation_screen.dart';

class OrderController extends GetxController {
  final isLoading = false.obs;

  // Danh sách lịch sử đơn hàng
  var myOrders = <OrderModel>[].obs;

  // URL API Backend (10.0.2.2 cho Emulator, dùng IP LAN nếu chạy máy thật)
  static const String baseUrl = 'http://10.0.2.2:5001/api/orders';

  // ========================================================================
  // 1. PLACE ORDER PROCESS - HÀM XỬ LÝ CHÍNH TỪ CHECKOUT SCREEN
  // ========================================================================
  void placeOrderProcess() async {
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();
    final UserController userController = Get.find<UserController>();

    // Tìm AddressController (Đảm bảo đã được khởi tạo bên CheckoutScreen)
    final AddressController addressController =
        Get.isRegistered<AddressController>()
            ? Get.find<AddressController>()
            : Get.put(AddressController());

    // --- BƯỚC 1: VALIDATE (KIỂM TRA) ---
    // 1.1 Kiểm tra giỏ hàng
    if (shoppingController.shoppingItems.isEmpty) {
      Get.snackbar('Giỏ hàng trống', 'Vui lòng chọn món trước khi thanh toán',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    // 1.2 Kiểm tra địa chỉ
    final address = addressController.selectedAddress.value;
    if (address.isEmpty || address == "Chưa chọn địa chỉ") {
      Get.snackbar(
          'Thiếu địa chỉ', 'Vui lòng chọn hoặc định vị địa chỉ giao hàng',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    // 1.3 Kiểm tra đăng nhập (Token)
    if (userController.token.value.isEmpty) {
      Get.snackbar('Lỗi xác thực', 'Vui lòng đăng nhập lại để đặt hàng',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    // --- BƯỚC 2: HIỂN THỊ LOADING ---
    isLoading.value = true;
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // --- BƯỚC 3: CHUẨN BỊ DỮ LIỆU ---
      final customerName = userController.userName.value.isEmpty
          ? 'Khách lẻ'
          : userController.userName.value;

      final customerPhone = userController.userPhone.value.isEmpty
          ? '0000000000'
          : userController.userPhone.value;

      final totalAmount = shoppingController.totalPrice.value;

      // Map dữ liệu từ giỏ hàng sang List<ShoppingItemModel>
      // Lưu ý: ShoppingItemModel cần phù hợp để truyền vào createOrder
      final List<ShoppingItemModel> items = shoppingController.shoppingItems
          .map((item) => ShoppingItemModel(
                product: item.product,
                quantity: item.quantity,
                selectedOptions: item.selectedOptions,
                notes: item.notes,
              ))
          .toList();

      // --- BƯỚC 4: GỌI API ---
      bool success = await createOrder(
        customerName: customerName,
        customerPhone: customerPhone,
        customerAddress: address, // Địa chỉ từ GPS
        notes: '', // Ghi chú tổng đơn hàng (nếu có input nhập)
        items: items,
        totalPrice: totalAmount,
      );

      // --- BƯỚC 5: XỬ LÝ KẾT QUẢ ---
      if (Get.isDialogOpen ?? false) Get.back(); // Tắt loading dialog
      isLoading.value = false;

      if (success) {
        // Xóa giỏ hàng sau khi đặt thành công
        shoppingController.clearShopping();

        // Tạo mã đơn hàng giả lập hoặc lấy từ response (ở đây mình tạo giả)
        final orderNumber =
            'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

        // Điều hướng sang màn hình Cảm ơn
        Get.off(() => OrderConfirmationScreen(
              orderNumber: orderNumber,
              totalAmount: totalAmount,
            ));
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back(); // Tắt loading dialog
      isLoading.value = false;

      print('CRITICAL ERROR: $e');
      Get.snackbar(
        'Lỗi hệ thống',
        'Đã có lỗi xảy ra: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  // ========================================================================
  // 2. GỌI API TẠO ĐƠN HÀNG (API CALL)
  // ========================================================================
  Future<bool> createOrder({
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    required String notes,
    required List<ShoppingItemModel> items,
    required double totalPrice,
  }) async {
    try {
      final UserController userController = Get.find<UserController>();
      String token = userController.token.value;

      // CHUẨN BỊ BODY REQUEST
      final orderData = {
        'customerName': customerName,
        'phone': customerPhone,
        'address': customerAddress,
        'totalAmount': totalPrice,
        'status': 'Pending',
        'note': notes,

        // Map items: Chuyển đổi options phức tạp thành chuỗi String dễ đọc
        'items': items.map((item) {
          return {
            'product': item.product.id,
            'name': item.product.name,
            'quantity': item.quantity,
            'price': item.product.price,
            'options': _getOptionsString(item.selectedOptions),

            'note': item.notes, // Ghi chú từng món
          };
        }).toList(),
      };

      print("Sending Order Data: ${jsonEncode(orderData)}");

      // Gửi POST Request
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(orderData),
      );

      print("Response Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      print("API RESPONSE BODY: ${response.body}");

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      } else {
        final errorMsg = jsonDecode(response.body)['message'] ??
            'Lỗi không xác định từ Server';
        Get.snackbar('Đặt hàng thất bại', errorMsg,
            backgroundColor: Colors.red, colorText: Colors.white);
        return false;
      }
    } catch (e) {
      print("API Error: $e");
      Get.snackbar(
          'Lỗi kết nối', 'Không thể kết nối tới Server. Kiểm tra lại mạng.',
          backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    }
  }

  // Helper: Chuyển List<OptionGroup> thành String
  String _getOptionsString(List<dynamic> groups) {
    List<String> details = [];
    for (var group in groups) {
      for (var option in group.options) {
        if (option.isSelected) {
          details.add(option.name);
        }
      }
    }
    return details.join(', ');
  }

  // ========================================================================
  // 3. LẤY LỊCH SỬ ĐƠN HÀNG
  // ========================================================================
  Future<void> fetchMyOrders() async {
    try {
      isLoading.value = true;
      final UserController userController = Get.find<UserController>();
      String token = userController.token.value;

      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse('$baseUrl/my-orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        myOrders.value = body.map((item) => OrderModel.fromJson(item)).toList();
      } else {
        print('Fetch Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Fetch Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }

  var paymentMethod = 'COD'.obs; // Mặc định là Tiền mặt (COD)

  void setPaymentMethod(String method) {
    paymentMethod.value = method;
  }
}
