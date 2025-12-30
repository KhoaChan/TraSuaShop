import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/address_controller.dart';
import 'package:milktea_shop/controllers/user_controller.dart'; // Import UserController

class AddressCard extends StatelessWidget {
  const AddressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AddressController addressController = Get.find<AddressController>();
    // Lấy UserController để lấy Tên và SĐT
    final UserController userController = Get.find<UserController>();

    final TextEditingController addressEditCtrl = TextEditingController();
    final TextEditingController phoneEditCtrl = TextEditingController();

    // 1. Hàm sửa địa chỉ
    void showEditAddressDialog() {
      addressEditCtrl.text = addressController.selectedAddress.value;
      Get.defaultDialog(
        title: "Địa chỉ giao hàng",
        content: Column(
          children: [
            TextField(
              controller: addressEditCtrl,
              decoration: const InputDecoration(
                hintText: "Nhập số nhà, tên đường...",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        textConfirm: "Lưu",
        textCancel: "Hủy",
        confirmTextColor: Colors.white,
        onConfirm: () {
          if (addressEditCtrl.text.isNotEmpty) {
            addressController.setAddress(addressEditCtrl.text);
            Get.back();
          }
        },
      );
    }

    // 2. Hàm sửa số điện thoại
    void showEditPhoneDialog() {
      phoneEditCtrl.text = userController.userPhone.value;
      Get.defaultDialog(
        title: "Số điện thoại liên lạc",
        content: TextField(
          controller: phoneEditCtrl,
          keyboardType: TextInputType.phone,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "Nhập số điện thoại người nhận...",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.phone),
          ),
        ),
        textConfirm: "Lưu",
        textCancel: "Hủy",
        confirmTextColor: Colors.white,
        onConfirm: () {
          if (phoneEditCtrl.text.isNotEmpty) {
            // Cập nhật sđt vào controller
            userController.userPhone.value = phoneEditCtrl.text;
            Get.back();
          }
        },
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // --- PHẦN 1: THÔNG TIN LIÊN LẠC (MỚI THÊM) ---
          InkWell(
            onTap: showEditPhoneDialog, // Bấm vào để sửa SĐT
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.person_outline, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(() {
                      // Lấy dữ liệu từ UserController
                      final name = userController.userName.value.isEmpty
                          ? "Bạn"
                          : userController.userName.value;
                      final phone = userController.userPhone.value.isEmpty
                          ? "Bấm để thêm SĐT"
                          : userController.userPhone.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Người nhận:",
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              const SizedBox(width: 8),
                              const Text("|",
                                  style: TextStyle(color: Colors.grey)),
                              const SizedBox(width: 8),
                              Text(phone,
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color:
                                          userController.userPhone.value.isEmpty
                                              ? Colors.red
                                              : Colors.black)),
                            ],
                          ),
                        ],
                      );
                    }),
                  ),
                  const Icon(Icons.edit,
                      size: 16, color: Colors.grey), // Icon sửa nhỏ
                ],
              ),
            ),
          ),

          const Divider(height: 24),

          // --- PHẦN 2: ĐỊA CHỈ (CŨ) ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Giao tới:",
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Obx(() => Text(
                          addressController.isLoading.value
                              ? "Đang định vị..."
                              : addressController.selectedAddress.value,
                          style: const TextStyle(fontSize: 15, height: 1.4),
                        )),
                  ],
                ),
              ),
              IconButton(
                onPressed: showEditAddressDialog,
                icon: const Icon(Icons.edit, color: Colors.blue),
                tooltip: "Sửa địa chỉ",
              )
            ],
          ),

          const SizedBox(height: 8),

          // Nút định vị GPS
          InkWell(
            onTap: () => addressController.useCurrentLocation(),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.my_location, size: 18, color: Colors.blue),
                SizedBox(width: 8),
                Text("Dùng vị trí hiện tại",
                    style: TextStyle(
                        color: Colors.blue, fontWeight: FontWeight.w600)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
