import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/user_controller.dart';
import 'package:milktea_shop/view/signin_screen.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  // =========================================================
  // 1. CHỨC NĂNG: CHỈNH SỬA THÔNG TIN CÁ NHÂN
  // =========================================================
  void _showEditProfileDialog(BuildContext context) {
    final UserController userController = Get.find<UserController>();
    final nameCtrl = TextEditingController(text: userController.userName.value);
    final phoneCtrl =
        TextEditingController(text: userController.userPhone.value);

    Get.defaultDialog(
      title: "Cập nhật thông tin",
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      radius: 10,
      content: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Họ và tên",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Số điện thoại",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
          ],
        ),
      ),
      textConfirm: "Lưu thay đổi",
      textCancel: "Hủy",
      confirmTextColor: Colors.white,
      buttonColor: Theme.of(context).primaryColor,
      onConfirm: () {
        // --- LOGIC CẬP NHẬT ---
        // Tại đây bạn sẽ gọi API update profile thực tế
        if (nameCtrl.text.isNotEmpty) {
          userController.userName.value = nameCtrl.text;
          userController.userPhone.value = phoneCtrl.text;

          Get.back(); // Đóng dialog
          Get.snackbar("Thành công", "Đã cập nhật thông tin cá nhân",
              backgroundColor: Colors.green, colorText: Colors.white);
        }
      },
    );
  }

  // =========================================================
  // 2. CHỨC NĂNG: CÀI ĐẶT THÔNG BÁO (Giao diện)
  // =========================================================
  void _showNotificationSettings() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Cài đặt thông báo",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text("Thông báo đơn hàng"),
              subtitle: const Text("Nhận tin khi trạng thái đơn thay đổi"),
              value: true,
              activeColor: Colors.blue,
              onChanged: (val) {},
            ),
            SwitchListTile(
              title: const Text("Khuyến mãi"),
              subtitle: const Text("Nhận tin về voucher, ưu đãi mới"),
              value: false,
              activeColor: Colors.blue,
              onChanged: (val) {},
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text("Đóng"),
              ),
            )
          ],
        ),
      ),
    );
  }

  // =========================================================
  // 3. CHỨC NĂNG: VỀ ỨNG DỤNG
  // =========================================================
  void _showAboutApp(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: "MilkTea Shop Admin",
      applicationVersion: "1.0.0",
      applicationIcon:
          const Icon(Icons.local_drink, size: 50, color: Colors.blue),
      children: [
        const Text("Ứng dụng quản lý cửa hàng trà sữa."),
        const Text("Phát triển bởi: Team Flutter Dev."),
        const SizedBox(height: 10),
        const Text("© 2025 All rights reserved."),
      ],
    );
  }

  // =========================================================
  // 4. CHỨC NĂNG: ĐĂNG XUẤT
  // =========================================================
  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Đăng xuất"),
        content: const Text("Bạn có chắc muốn đăng xuất không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final UserController userController = Get.find<UserController>();
              userController.clearData();
              Get.offAll(() => SigninScreen());
            },
            child: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserController userController = Get.find<UserController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cài đặt tài khoản"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // --- HEADER AVATAR ---
            Obx(() => Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.redAccent.withOpacity(0.2),
                        child: Text(
                          userController.userName.value.isNotEmpty
                              ? userController.userName.value[0].toUpperCase()
                              : "A",
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        userController.userName.value,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        userController.userEmail.value,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Text(
                          userController.role.value.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                )),

            const SizedBox(height: 30),

            // --- MENU ITEM ---
            _buildSectionHeader("Tài khoản"),

            // Chỉ còn chức năng Chỉnh sửa thông tin
            _buildSettingItem(Icons.person_outline, "Chỉnh sửa thông tin",
                () => _showEditProfileDialog(context)),

            // Đã xóa phần "Đổi mật khẩu"

            const SizedBox(height: 10),
            _buildSectionHeader("Ứng dụng"),
            _buildSettingItem(Icons.notifications_outlined, "Cài đặt thông báo",
                () => _showNotificationSettings()),
            _buildSettingItem(Icons.info_outline, "Về ứng dụng",
                () => _showAboutApp(context)),

            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: () => _handleLogout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  foregroundColor: Colors.red,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Đăng xuất",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: const TextStyle(
                color: Colors.grey, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black54),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
