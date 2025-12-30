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

// Import Screens
import 'package:milktea_shop/features/order%20confirmation/screens/order_confirmation_screen.dart';

class OrderController extends GetxController {
  final isLoading = false.obs;

  // Danh sách lịch sử đơn hàng
  var myOrders = <OrderModel>[].obs;

  // Quản lý phương thức thanh toán
  var paymentMethod = 'COD'.obs;

  // URL API Backend
  static const String baseUrl = 'http://10.0.2.2:5001/api/orders';

  // --- CẤU HÌNH TÀI KHOẢN NGÂN HÀNG (VIETQR) ---
  final String myBankId = "MB"; // Ngân hàng MB
  final String myAccountNo = "0365893363"; // Số tài khoản
  final String myAccountName = "NGUYEN QUOC HUY"; // Tên chủ tài khoản
  // ---------------------------------------------

  void setPaymentMethod(String method) {
    paymentMethod.value = method;
  }

  // ========================================================================
  // 1. PLACE ORDER PROCESS - HÀM XỬ LÝ CHÍNH
  // ========================================================================
  void placeOrderProcess() async {
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();
    final UserController userController = Get.find<UserController>();
    final AddressController addressController =
        Get.isRegistered<AddressController>()
            ? Get.find<AddressController>()
            : Get.put(AddressController());

    // --- BƯỚC 1: VALIDATE ---
    if (shoppingController.shoppingItems.isEmpty) {
      Get.snackbar('Giỏ hàng trống', 'Vui lòng chọn món trước khi thanh toán',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final address = addressController.selectedAddress.value;
    if (address.isEmpty || address == "Chưa chọn địa chỉ") {
      Get.snackbar(
          'Thiếu địa chỉ', 'Vui lòng chọn hoặc định vị địa chỉ giao hàng',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    if (userController.token.value.isEmpty) {
      Get.snackbar('Lỗi xác thực', 'Vui lòng đăng nhập lại để đặt hàng',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    // --- BƯỚC 2: PHÂN LUỒNG THANH TOÁN ---
    if (paymentMethod.value == 'TRANSFER') {
      // === TRƯỜNG HỢP 1: CHUYỂN KHOẢN ===
      // Tạo mã giao dịch tạm
      String tempCode =
          "DH${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}";

      // Hiện QR trước (Lưu ý: dùng totalPrice hiện tại là giá đã giảm để thanh toán)
      showTransferQR(
          amount: shoppingController.totalPrice.value,
          transactionCode: tempCode,
          onConfirm: () {
            // Gửi kèm mã tempCode vào ghi chú
            _executeOrderCreation(noteLog: "Đã CK qua QR. Mã GD: $tempCode");
          });
    } else {
      // === TRƯỜNG HỢP 2: COD (TIỀN MẶT) ===
      _executeOrderCreation(noteLog: "");
    }
  }

  // ========================================================================
  // 2. HÀM THỰC THI TẠO ĐƠN HÀNG (ĐÃ CẬP NHẬT LOGIC COUPON)
  // ========================================================================
  void _executeOrderCreation({required String noteLog}) async {
    final ShoppingController shoppingController =
        Get.find<ShoppingController>();
    final UserController userController = Get.find<UserController>();
    final AddressController addressController = Get.find<AddressController>();

    isLoading.value = true;
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final customerName = userController.userName.value.isEmpty
          ? 'Khách lẻ'
          : userController.userName.value;
      final customerPhone = userController.userPhone.value.isEmpty
          ? '0000000000'
          : userController.userPhone.value;

      // --- XỬ LÝ GIÁ TIỀN & COUPON ---
      // 1. Lấy số tiền giảm và mã giảm
      double discountVal = shoppingController.discountAmount;
      String codeVal = shoppingController.couponCode.value;

      // 2. Tính lại TỔNG GỐC (Trước khi giảm) để gửi lên Server
      // Backend sẽ tự động: totalAmount - discountAmount = finalAmount
      double finalTotal =
          shoppingController.totalPrice.value; // Đây là giá khách phải trả
      double originalTotal = finalTotal + discountVal; // Đây là giá gốc

      final List<ShoppingItemModel> items = shoppingController.shoppingItems
          .map((item) => ShoppingItemModel(
                product: item.product,
                quantity: item.quantity,
                selectedOptions: item.selectedOptions,
                notes: item.notes,
              ))
          .toList();

      // Gọi API createOrder (Gửi kèm couponCode và discountAmount)
      String? createdOrderId = await createOrder(
          customerName: customerName,
          customerPhone: customerPhone,
          customerAddress: addressController.selectedAddress.value,
          notes: noteLog,
          items: items,
          totalPrice: originalTotal, // GỬI GIÁ GỐC
          couponCode: codeVal, // GỬI MÃ
          discountAmount: discountVal // GỬI SỐ TIỀN GIẢM
          );

      // Tắt Loading
      if (Get.isDialogOpen ?? false) Get.back();
      isLoading.value = false;

      if (createdOrderId != null) {
        // Xóa giỏ hàng và xóa coupon
        shoppingController.clearShopping();

        // Tạo mã hiển thị đơn hàng
        final displayOrderNumber =
            'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

        // Chuyển sang màn hình Success
        Get.off(() => OrderConfirmationScreen(
              orderNumber: displayOrderNumber,
              totalAmount: finalTotal, // Hiển thị số tiền thực trả
            ));
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      isLoading.value = false;
      print('CRITICAL ERROR: $e');
      Get.snackbar('Lỗi hệ thống', '$e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // ========================================================================
  // 3. API TẠO ĐƠN HÀNG (ĐÃ CẬP NHẬT BODY)
  // ========================================================================
  Future<String?> createOrder({
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    required String notes,
    required List<ShoppingItemModel> items,
    required double totalPrice,
    // Thêm tham số tùy chọn
    String couponCode = '',
    double discountAmount = 0.0,
  }) async {
    try {
      final UserController userController = Get.find<UserController>();
      String token = userController.token.value;

      final orderData = {
        'customerName': customerName,
        'phone': customerPhone,
        'address': customerAddress,
        'totalAmount': totalPrice, // Giá gốc
        'couponCode': couponCode, // Mã giảm giá
        'discountAmount': discountAmount, // Số tiền giảm
        'status': paymentMethod.value == 'TRANSFER' ? 'Processing' : 'Pending',
        'note': notes,
        'items': items.map((item) {
          return {
            'product': item.product.id,
            'name': item.product.name,
            'quantity': item.quantity,
            'price': item.product.price,
            'options': _getOptionsString(item.selectedOptions),
            'note': item.notes,
          };
        }).toList(),
      };

      print("Sending Order Data: ${jsonEncode(orderData)}");

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(orderData),
      );

      print("Response Code: ${response.statusCode}");

      if (response.statusCode == 201 || response.statusCode == 200) {
        final resBody = jsonDecode(response.body);
        if (resBody['data'] != null && resBody['data']['_id'] != null) {
          return resBody['data']['_id'];
        }
        return resBody['_id'];
      } else {
        final errorMsg = jsonDecode(response.body)['message'] ?? 'Lỗi server';
        Get.snackbar('Đặt hàng thất bại', errorMsg,
            backgroundColor: Colors.red, colorText: Colors.white);
        return null;
      }
    } catch (e) {
      print("API Error: $e");
      Get.snackbar('Lỗi kết nối', 'Không thể kết nối tới Server.',
          backgroundColor: Colors.red, colorText: Colors.white);
      return null;
    }
  }

  // ========================================================================
  // 4. HIỂN THỊ DIALOG QUÉT MÃ QR (GIỮ NGUYÊN)
  // ========================================================================
  void showTransferQR(
      {required double amount,
      required String transactionCode,
      required VoidCallback onConfirm}) {
    final String qrUrl =
        "https://img.vietqr.io/image/$myBankId-$myAccountNo-compact2.png?amount=${amount.toInt()}&addInfo=$transactionCode&accountName=$myAccountName";

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "THANH TOÁN QR",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue),
              ),
              const SizedBox(height: 5),
              const Text("Quét mã để thanh toán trước khi tạo đơn",
                  style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 15),

              // Ảnh QR
              Container(
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    qrUrl,
                    height: 250,
                    width: 250,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                          height: 250,
                          width: 250,
                          child: Center(child: CircularProgressIndicator()));
                    },
                    errorBuilder: (c, e, s) => const SizedBox(
                      height: 250,
                      width: 250,
                      child: Center(
                          child: Text("Lỗi tải mã QR",
                              textAlign: TextAlign.center)),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
              Text("Số tiền: ${_formatCurrency(amount)}",
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.red)),

              const SizedBox(height: 5),
              Text("Nội dung CK: $transactionCode",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12, fontStyle: FontStyle.italic)),

              const SizedBox(height: 20),

              // NÚT XÁC NHẬN ĐÃ CHUYỂN
              ElevatedButton(
                onPressed: () {
                  Get.back(); // 1. Đóng Dialog QR trước
                  onConfirm(); // 2. Gọi hàm tạo đơn hàng (Callback)
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                child: const Text("TÔI ĐÃ CHUYỂN KHOẢN",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),

              // NÚT HỦY
              TextButton(
                  onPressed: () {
                    Get.back();
                  },
                  child: const Text("Hủy bỏ / Quay lại"))
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Helper Functions
  String _formatCurrency(double amount) {
    return "${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}đ";
  }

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
          'Authorization': 'Bearer $token'
        },
      );
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        myOrders.value = body.map((item) => OrderModel.fromJson(item)).toList();
      }
    } catch (e) {
      print('Fetch Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
