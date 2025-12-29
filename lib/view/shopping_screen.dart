import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/view/cart_screen.dart';
import 'package:milktea_shop/view/widgets/category_chips.dart';
import 'package:milktea_shop/view/widgets/product_grid.dart';

class ShoppingScreen extends StatelessWidget {
  ShoppingScreen({super.key});

  // Controller đã được init ở MainScreen, giờ chỉ cần find
  final ShoppingController shoppingController = Get.find<ShoppingController>();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Nếu list rỗng thì load lại
    if (shoppingController.products.isEmpty) {
      shoppingController.fetchProducts();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mua hàng'),
        centerTitle: true,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Get.to(() => CartScreen()),
              ),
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
          )
        ],
      ),
      body: Column(
        children: [
          //  THANH TÌM KIẾM
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => shoppingController.searchProducts(val),
              decoration: InputDecoration(
                hintText: "Tìm món ăn...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),

          //  BỘ LỌC DANH MỤC (Đã thêm vào đây)
          const CategoryChips(),

          //  DANH SÁCH MÓN ĂN (GRID)
          Expanded(
            child: Obx(() {
              if (shoppingController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              // Truyền danh sách ĐÃ LỌC
              return ProductGrid(
                products: shoppingController.filteredProducts.toList(),
                isScrollable: true,
              );
            }),
          ),
        ],
      ),
    );
  }
}
