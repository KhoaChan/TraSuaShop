import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/utils/app_textstyles.dart';
import 'package:milktea_shop/utils/number_formatter.dart';
import 'package:milktea_shop/view/widgets/filter_bottom_sheet.dart';
import 'package:milktea_shop/view/widgets/product_grid.dart';

class AllProductScreen extends StatelessWidget {
  const AllProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shoppingController = Get.find<ShoppingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (shoppingController.products.isEmpty) {
      shoppingController.fetchProducts();
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        // --- SỬA TIÊU ĐỀ CHO HỢP LOGIC ---
        title: Text(
          'Sản phẩm bán chạy', // Đổi từ "Tất cả sản phẩm" -> "Sản phẩm bán chạy"
          style: AppTextstyles.withColor(
            AppTextstyles.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: Obx(() {
        if (shoppingController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Lấy tất cả và sắp xếp bán chạy
        List<Product> sortedList = List.from(shoppingController.products);
        sortedList.sort((a, b) => b.soldCount.compareTo(a.soldCount));

        // Truyền vào Grid
        return ProductGrid(
          products: sortedList,
          isScrollable: true, // Cho phép cuộn
        );
      }),
    );
  }
}
