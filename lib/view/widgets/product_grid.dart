import 'package:flutter/material.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/view/widgets/product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final bool isScrollable;

  const ProductGrid({
    super.key,
    required this.products,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text("Không tìm thấy sản phẩm nào"),
        ),
      );
    }

    return GridView.builder(
      // Vẫn giữ Key để fix lỗi RangeError khi search
      key: ValueKey(products.length),

      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      shrinkWrap: !isScrollable,
      physics: isScrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),

      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.70,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        // Không cần tạo tag nữa, truyền thẳng product vào
        return ProductCard(product: products[index]);
      },
    );
  }
}
