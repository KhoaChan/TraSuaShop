import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:milktea_shop/controllers/shopping_controller.dart';
import 'package:milktea_shop/controllers/wish_list_controller.dart';
import 'package:milktea_shop/models/item_option.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/utils/app_textstyles.dart';
import 'package:share_plus/share_plus.dart';
import 'package:milktea_shop/utils/number_formatter.dart';
import 'package:milktea_shop/view/widgets/option_group.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.heroTag,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late List<OptionGroup> _optionGroups;
  int _quantity = 1;
  late TextEditingController _noteController;
  late TextEditingController _quantityController;
  final int _maxQuantityLimit = 50;

  final ShoppingController shoppingController = Get.find<ShoppingController>();
  final WishListController wishListController = Get.put(WishListController());

  @override
  void initState() {
    super.initState();
    _optionGroups = _createInitialOptionGroups();
    _noteController = TextEditingController();
    _quantityController = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    _noteController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  String _getCategoryName(String categoryId) {
    if (shoppingController.categories.isEmpty) return categoryId;
    try {
      final category = shoppingController.categories
          .firstWhere((cat) => cat.id == categoryId);
      return category.name;
    } catch (e) {
      return categoryId;
    }
  }

  List<OptionGroup> _createInitialOptionGroups() {
    return [
      OptionGroup(
          title: 'Kích Cỡ',
          isRequired: true,
          isSingleChoice: true,
          options: [
            ItemOption(name: 'Size M', price: 0.0),
            ItemOption(name: 'Size L', price: 5000),
            ItemOption(name: 'Size XL', price: 10000),
          ]),
      OptionGroup(
          title: 'Mức Đường',
          isRequired: true,
          isSingleChoice: true,
          options: [
            ItemOption(name: '100% Đường'),
            ItemOption(name: '70% Đường'),
            ItemOption(name: '50% Đường'),
            ItemOption(name: '30% Đường'),
            ItemOption(name: 'Không Đường'),
          ]),
      OptionGroup(
          title: 'Mức Đá',
          isRequired: true,
          isSingleChoice: true,
          options: [
            ItemOption(name: '100% Đá'),
            ItemOption(name: '70% Đá'),
            ItemOption(name: '50% Đá'),
            ItemOption(name: 'Ít Đá'),
            ItemOption(name: 'Không Đá'),
          ]),
      OptionGroup(
          title: 'Topping',
          isRequired: false,
          isSingleChoice: false,
          options: [
            ItemOption(name: 'Trân châu đen', price: 5000),
            ItemOption(name: 'Thạch phô mai', price: 8000),
            ItemOption(name: 'Kem Cheese', price: 10000),
          ]),
    ];
  }

  void _handleOptionSelection(int groupIndex, int optionIndex) {
    setState(() {
      final group = _optionGroups[groupIndex];
      final option = group.options[optionIndex];
      if (group.isSingleChoice) {
        if (!option.isSelected) {
          for (var opt in group.options) opt.isSelected = false;
          option.isSelected = true;
        }
      } else {
        option.isSelected = !option.isSelected;
      }
    });
  }

  double _calculateTotalPrice() {
    double basePrice = widget.product.price;
    double optionPrice = 0.0;
    for (var group in _optionGroups) {
      for (var option in group.options) {
        if (option.isSelected) optionPrice += option.price;
      }
    }
    return basePrice + optionPrice;
  }

  double _calculateFinalTotal() {
    double pricePerUnit = _calculateTotalPrice();
    double total = pricePerUnit * _quantity;
    if (_quantity > 20) total = total * 0.85;
    return total;
  }

  void _updateQuantity(int newQuantity) {
    if (newQuantity > _maxQuantityLimit) {
      if (!Get.isSnackbarOpen) {
        Get.snackbar('Giới hạn', 'Tối đa $_maxQuantityLimit ly.',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 2));
      }
      setState(() {
        _quantity = _maxQuantityLimit;
        _quantityController.text = _maxQuantityLimit.toString();
        _quantityController.selection = TextSelection.fromPosition(
            TextPosition(offset: _quantityController.text.length));
      });
      return;
    }
    if (newQuantity < 1) {
      setState(() {
        _quantity = 1;
        _quantityController.text = "1";
      });
      return;
    }
    if (newQuantity >= 1) {
      setState(() {
        _quantity = newQuantity;
        if (_quantityController.text != newQuantity.toString()) {
          _quantityController.text = newQuantity.toString();
        }
      });
      if (newQuantity == 21 && !Get.isSnackbarOpen) {
        Get.snackbar('Ưu đãi!', 'Giảm 15% cho > 20 ly',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white);
      }
    }
  }

  void _onQuantitySubmitted(String value) {
    int? val = int.tryParse(value);
    _updateQuantity(val ?? 1);
  }

  // ... (Giữ nguyên fixImageUrl, _buildImage, _shareProduct)
  String fixImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.contains('localhost'))
      return url.replaceAll('localhost', '10.0.2.2');
    if (!url.startsWith('http'))
      return 'http://10.0.2.2:5001/${url.startsWith('/') ? url.substring(1) : url}';
    return url;
  }

  Widget _buildImage(String rawUrl) {
    final String finalUrl = fixImageUrl(rawUrl);
    if (finalUrl.isEmpty)
      return const Icon(Icons.image_not_supported,
          color: Colors.grey, size: 80);
    return Image.network(finalUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => Image.asset(finalUrl, fit: BoxFit.cover));
  }

  Future<void> _shareProduct(
      BuildContext context, String name, String desc) async {
    final box = context.findRenderObject() as RenderBox?;
    await Share.share('$name\n$desc',
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size);
  }

  void _addToCart() {
    OptionGroup? missingGroup;

    for (var group in _optionGroups) {
      if (group.isRequired) {
        bool hasSelection = group.options.any((option) => option.isSelected);
        if (!hasSelection) {
          missingGroup = group;
          break;
        }
      }
    }

    // 2. Xử lý logic
    if (missingGroup != null) {
      Get.snackbar(
        'Chưa chọn ${missingGroup.title}',
        'Vui lòng chọn một tùy chọn trong mục ${missingGroup.title} để tiếp tục.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
    } else {
      FocusScope.of(context).unfocus();

      // Thêm vào giỏ
      shoppingController.addToShopping(
        widget.product,
        options: _optionGroups,
        notes: _noteController.text.trim(),
        quantity: _quantity,
      );

      Navigator.of(context).pop();

      // Hiện thông báo
      Get.snackbar(
        'Thành công',
        'Đã thêm ${widget.product.name} vào giỏ hàng',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 1),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    return GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3), shape: BoxShape.circle),
              child: IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white)),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle),
                child: IconButton(
                    onPressed: () => _shareProduct(context, widget.product.name,
                        widget.product.descriptions),
                    icon: const Icon(Icons.share, color: Colors.white)),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          AspectRatio(
                              aspectRatio: 4 / 3,
                              child: _buildImage(widget.product.imageUrl)),
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: Obx(() {
                              bool isFav =
                                  wishListController.isFavorite(widget.product);
                              return Container(
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 5)
                                    ]),
                                child: IconButton(
                                    onPressed: () => wishListController
                                        .toggleFavorite(widget.product),
                                    icon: Icon(
                                        isFav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color:
                                            isFav ? Colors.red : Colors.grey)),
                              );
                            }),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                    child: Text(widget.product.name,
                                        style: AppTextstyles.withColor(
                                            AppTextstyles.h2,
                                            Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .color!))),
                                Text(
                                    NumberFormatter.formatPrice(
                                        widget.product.price),
                                    style: AppTextstyles.withColor(
                                        AppTextstyles.h2,
                                        Theme.of(context).primaryColor)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Obx(() => Text(
                                _getCategoryName(widget.product.category),
                                style: TextStyle(
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                    fontSize: 16))),
                            const SizedBox(height: 12),

                            // --- DỮ LIỆU THẬT Ở ĐÂY ---
                            Row(
                              children: [
                                Icon(Icons.shopping_bag_outlined,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                    size: 18),
                                const SizedBox(width: 4),
                                // Hiển thị soldCount thật từ Database
                                Text('Đã bán: ${widget.product.soldCount}',
                                    style: TextStyle(
                                        color: isDark
                                            ? Colors.grey[300]
                                            : Colors.grey[700],
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                            // ---------------------------

                            const Divider(height: 30),
                            const Text("Mô tả",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                                widget.product.descriptions.isNotEmpty
                                    ? widget.product.descriptions
                                    : "Chưa có mô tả.",
                                style: TextStyle(
                                    color: Colors.grey[600], height: 1.4)),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: OptionGroupWidget(
                            optionGroups: _optionGroups,
                            onOptionChanged: _handleOptionSelection),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ghi chú thêm',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _noteController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                  hintText: 'Ví dụ: Ít đá, nhiều trân châu...',
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.all(12)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildBottomBar(context),
        ));
  }

  Widget _buildBottomBar(BuildContext context) {
    double pricePerUnit = _calculateTotalPrice();
    double currentTotal = _calculateFinalTotal();
    double discountAmount =
        (_quantity > 20) ? (pricePerUnit * _quantity * 0.15) : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5))
      ]),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_quantity > 20) ...[
                      Text(
                          NumberFormatter.formatPrice(pricePerUnit * _quantity),
                          style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough)),
                      Text(
                          'Giảm 15%: -${NumberFormatter.formatPrice(discountAmount)}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.bold)),
                    ],
                    Text(NumberFormatter.formatPrice(currentTotal),
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor)),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      IconButton(
                          icon: const Icon(Icons.remove, size: 20),
                          color: Theme.of(context).primaryColor,
                          onPressed: () => _updateQuantity(_quantity - 1),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 40, minHeight: 40)),
                      Container(
                        width: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            border: Border.symmetric(
                                vertical: BorderSide(
                                    color: Colors.grey.withOpacity(0.3)))),
                        child: TextField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: AppTextstyles.h3,
                          decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 8)),
                          onSubmitted: _onQuantitySubmitted,
                          onTapOutside: (event) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            _onQuantitySubmitted(_quantityController.text);
                          },
                        ),
                      ),
                      IconButton(
                          icon: const Icon(Icons.add, size: 20),
                          color: Theme.of(context).primaryColor,
                          onPressed: () => _updateQuantity(_quantity + 1),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 40, minHeight: 40)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addToCart,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: const Text('Thêm vào Giỏ hàng',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
