import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/controllers/wish_list_controller.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/utils/number_formatter.dart';
import 'package:milktea_shop/view/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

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
    final shoppingController = Get.find<ShoppingController>();
    final wishListController = Get.put(WishListController());

    return GestureDetector(
      onTap: () {
        // Chuyển màn hình bình thường, không cần tag
        Get.to(() => ProductDetailScreen(product: product));
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. ẢNH + TIM + HẾT HÀNG ---
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(12)),
                    // KHÔNG CÒN HERO WIDGET Ở ĐÂY NỮA
                    child: Image.network(
                      fixImageUrl(product.imageUrl),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: const Center(
                            child: Icon(Icons.image_not_supported)),
                      ),
                    ),
                  ),

                  // Nút Tim
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Obx(() {
                      final isFavorite = wishListController.isFavorite(product);
                      return CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.8),
                        radius: 16,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.grey,
                            size: 20,
                          ),
                          onPressed: () =>
                              wishListController.toggleFavorite(product),
                        ),
                      );
                    }),
                  ),

                  // Nhãn Hết hàng
                  if (!product.isAvailable)
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(12)),
                      ),
                      child: const Center(
                        child: Text("HẾT HÀNG",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    )
                ],
              ),
            ),

            // --- 2. TÊN & GIÁ ---
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    NumberFormatter.formatPrice(product.price),
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // --- 3. NÚT THÊM VÀO GIỎ ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: product.isAvailable
                    ? () => shoppingController.addToShopping(product)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(12)),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text("Thêm vào giỏ",
                    style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
