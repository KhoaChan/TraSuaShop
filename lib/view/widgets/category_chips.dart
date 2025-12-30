import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/utils/app_textstyles.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final shoppingController = Get.find<ShoppingController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Sử dụng Obx để tự động cập nhật khi danh sách danh mục tải xong
    return SizedBox(
      height: 60,
      child: Obx(() {
        final categories = shoppingController.categories;

        if (categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final category = categories[index];

            return Obx(() {
              final isSelected =
                  shoppingController.selectedCategoryId.value == category.id;

              return ChoiceChip(
                label: Text(
                  category.name, // Hiển thị Tên
                  style: AppTextstyles.withColor(
                    isSelected
                        ? AppTextstyles.withWeight(
                            AppTextstyles.bodySmall, FontWeight.w600)
                        : AppTextstyles.bodySmall,
                    isSelected
                        ? Colors.white
                        : isDark
                            ? Colors.grey[300]!
                            : Colors.grey[600]!,
                  ),
                ),
                selected: isSelected,
                onSelected: (bool selected) {
                  if (selected) {
                    shoppingController.filterByCategory(category.id);
                  }
                },
                selectedColor: Theme.of(context).primaryColor,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide.none,
                ),
                showCheckmark: false,
              );
            });
          },
        );
      }),
    );
  }
}
