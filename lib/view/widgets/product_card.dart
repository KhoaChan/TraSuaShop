import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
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
    // Logic mở chi tiết (vẫn cho mở xem dù hết hàng, tùy bạn chọn)
    void openDetail() {
      Get.to(() => ProductDetailScreen(product: product));
    }

    return GestureDetector(
      onTap: openDetail,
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

                  // Nhãn Hết hàng (Overlay trên ảnh)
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

            // --- 3. NÚT THÊM VÀO GIỎ (ĐÃ SỬA) ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                // Logic: Nếu hết hàng -> null (disable nút)
                onPressed: product.isAvailable ? openDetail : null,

                style: ElevatedButton.styleFrom(
                  // Logic màu: Còn hàng -> Màu chính, Hết hàng -> Màu xám
                  backgroundColor: product.isAvailable
                      ? Theme.of(context).primaryColor
                      : Colors.grey,

                  // Màu khi bị disable
                  disabledBackgroundColor: Colors.grey,
                  disabledForegroundColor: Colors.white,

                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(12)),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),

                // Logic chữ: Thay đổi nội dung text
                child: Text(
                  product.isAvailable ? "Thêm vào giỏ" : "Hết hàng",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
