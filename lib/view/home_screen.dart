import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/theme_controller.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/controllers/notification_controller.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/utils/number_formatter.dart';
import 'package:milktea_shop/view/all_product_screen.dart';
import 'package:milktea_shop/view/shopping_screen.dart';
import 'package:milktea_shop/view/widgets/product_grid.dart';
import 'package:milktea_shop/view/widgets/sale_banner.dart';
import 'package:milktea_shop/view/cart_screen.dart'; // <--- 1. THÊM IMPORT NÀY

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String fixImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.contains('localhost')) {
      return url.replaceAll('localhost', '10.0.2.2');
    }
    if (!url.startsWith('http')) {
      if (url.startsWith('/')) return 'http://10.0.2.2:5001$url';
      return 'http://10.0.2.2:5001/$url';
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final notificationController = Get.put(NotificationController());
    final shoppingController = Get.find<ShoppingController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            shoppingController.fetchProducts();
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              // 👤 Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundImage: AssetImage(
                          'assets/images/avatar-with-black-hair-and-hoodie.png'),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hi', style: TextStyle(color: Colors.grey)),
                        Text('Good day',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Spacer(),

                    // Icon Thông báo
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined),
                          onPressed: () {},
                        ),
                      ],
                    ),

                    // --- 2. ICON GIỎ HÀNG (ĐÃ SỬA: CÓ BADGE SỐ LƯỢNG) ---
                    Stack(
                      children: [
                        IconButton(
                          // Dùng outlined để đồng bộ với icon thông báo bên cạnh
                          icon: const Icon(Icons.shopping_cart_outlined),
                          onPressed: () =>
                              Get.to(() => CartScreen()), // Chuyển đến Giỏ hàng
                        ),
                        // Badge hiển thị số lượng
                        Obx(() => shoppingController.count > 0
                            ? Positioned(
                                right: 5,
                                top: 5,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${shoppingController.count}',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 10),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink()),
                      ],
                    ),
                    // ----------------------------------------------------

                    GetBuilder<ThemeController>(
                      builder: (controller) => IconButton(
                        onPressed: () => controller.toggleTheme(),
                        icon: Icon(
                          controller.isDarkMode
                              ? Icons.light_mode
                              : Icons.dark_mode,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ... Các phần còn lại (Banner, Grid) giữ nguyên ...
              const SaleBanner(),

              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sản phẩm phổ biến',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () => Get.to(() => const AllProductScreen()),
                      child: Text(
                        'Hiển thị tất cả',
                        style: TextStyle(color: Theme.of(context).primaryColor),
                      ),
                    ),
                  ],
                ),
              ),

              Obx(() {
                if (shoppingController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                List<Product> popularProducts =
                    List.from(shoppingController.products);
                popularProducts
                    .sort((a, b) => b.soldCount.compareTo(a.soldCount));
                final displayList = popularProducts.take(6).toList();

                return ProductGrid(
                  products: displayList,
                  isScrollable: false,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
