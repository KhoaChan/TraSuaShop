import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/features/shipping_address/controller/address_controller.dart';

class AddressCard extends StatelessWidget {
  const AddressCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject AddressController
    final AddressController controller = Get.put(AddressController());

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Địa chỉ giao hàng",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),

                      // Hiển thị địa chỉ từ Controller (Obx để tự cập nhật)
                      Obx(() => Text(
                            controller.isLoading.value
                                ? "Đang định vị..."
                                : controller.selectedAddress.value,
                            style:
                                TextStyle(color: Colors.grey[700], height: 1.3),
                          )),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),

            // Nút "Dùng vị trí hiện tại"
            InkWell(
              onTap: () => controller.useCurrentLocation(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.my_location, size: 18, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    "Dùng vị trí hiện tại",
                    style: TextStyle(
                        color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
