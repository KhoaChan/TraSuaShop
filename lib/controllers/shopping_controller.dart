import 'dart:convert'; // MỚI: Để decode JSON
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http; // MỚI: Để gọi API

import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/models/category_model.dart';
import 'package:milktea_shop/models/item_option.dart';
import '../services/api_service.dart';
import 'package:milktea_shop/models/shopping_item_model.dart';
import 'package:flutter/material.dart'; // Để dùng Colors

class ShoppingController extends GetxController {
  // ==================================================
  // PHẦN 1: QUẢN LÝ DANH SÁCH SẢN PHẨM
  // ==================================================
  var products = <Product>[].obs;
  var filteredProducts = <Product>[].obs;
  var isLoading = true.obs;

  var selectedCategoryId = 'ALL'.obs;
  var categories = <CategoryModel>[].obs;
  var shoppingItems = <ShoppingItemModel>[].obs;

  final _storage = GetStorage();
  List<dynamic> _favoriteIds = [];

  // --- [MỚI] BIẾN QUẢN LÝ COUPON ---
  var couponCode = ''.obs; // Mã code hiện tại
  var discountPercent = 0.obs; // % giảm giá
  var isCouponApplied = false.obs; // Trạng thái đã áp dụng chưa

  @override
  void onInit() {
    super.onInit();
    _favoriteIds = _storage.read<List>('favorites') ?? [];
    fetchInitialData();
  }

  void fetchInitialData() async {
    isLoading(true);
    try {
      await Future.wait([
        fetchCategories(),
        fetchProducts(),
      ]);
    } catch (e) {
      print("Lỗi tải dữ liệu ban đầu: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchCategories() async {
    try {
      var list = await ApiService.fetchCategories();
      var allOption = CategoryModel(id: 'ALL', name: 'Tất cả');
      categories.assignAll([allOption, ...list]);
    } catch (e) {
      print("Lỗi tải danh mục: $e");
      categories.assignAll([CategoryModel(id: 'ALL', name: 'Tất cả')]);
    }
  }

  Future<void> fetchProducts() async {
    try {
      var list = await ApiService.fetchProducts();
      if (list.isNotEmpty) {
        var mappedList = list.map((p) {
          if (_favoriteIds.contains(p.id)) {
            return Product(
              id: p.id,
              name: p.name,
              category: p.category,
              price: p.price,
              oldPrice: p.oldPrice,
              imageUrl: p.imageUrl,
              descriptions: p.descriptions,
              soldCount: p.soldCount,
              rating: p.rating,
              isAvailable: p.isAvailable,
              toppings: p.toppings,
              isFavorite: true,
            );
          }
          return p;
        }).toList();

        products.assignAll(mappedList);
        filterByCategory(selectedCategoryId.value);
      }
    } catch (e) {
      print("Lỗi tải sản phẩm: $e");
    }
  }

  void filterByCategory(String categoryId) {
    selectedCategoryId.value = categoryId;
    if (categoryId == 'ALL' || categoryId == 'Tất cả') {
      filteredProducts.assignAll(products);
    } else {
      var result = products.where((p) {
        bool matchId = p.category == categoryId;
        String catName = "";
        try {
          catName = categories.firstWhere((c) => c.id == categoryId).name;
        } catch (_) {}
        bool matchName = p.category.toLowerCase() == catName.toLowerCase();
        return matchId || matchName;
      }).toList();
      filteredProducts.assignAll(result);
    }
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      filterByCategory(selectedCategoryId.value);
    } else {
      filteredProducts.assignAll(products
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList());
    }
  }

  void toggleFavorite(String productId) {
    final index = products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      final old = products[index];
      bool newStatus = !old.isFavorite;

      if (newStatus) {
        if (!_favoriteIds.contains(productId)) _favoriteIds.add(productId);
      } else {
        _favoriteIds.remove(productId);
      }
      _storage.write('favorites', _favoriteIds);

      final newProduct = Product(
        id: old.id,
        name: old.name,
        category: old.category,
        price: old.price,
        oldPrice: old.oldPrice,
        imageUrl: old.imageUrl,
        descriptions: old.descriptions,
        soldCount: old.soldCount,
        rating: old.rating,
        isAvailable: old.isAvailable,
        toppings: old.toppings,
        isFavorite: newStatus,
      );

      products[index] = newProduct;
      final filterIndex = filteredProducts.indexWhere((p) => p.id == productId);
      if (filterIndex != -1) {
        filteredProducts[filterIndex] = newProduct;
      }
      products.refresh();
      filteredProducts.refresh();
    }
  }

  // ==================================================
  // PHẦN 2: QUẢN LÝ GIỎ HÀNG & COUPON (ĐÃ CẬP NHẬT)
  // ==================================================
  var totalPrice = 0.0.obs;

  int get count => shoppingItems.fold(0, (sum, item) => sum + item.quantity);

  // [MỚI] Getter để lấy số tiền được giảm (dùng hiển thị lên UI)
  double get discountAmount {
    if (!isCouponApplied.value) return 0.0;

    // Tính tổng tiền gốc trước
    double originalTotal = 0.0;
    for (var item in shoppingItems) {
      double itemOnePrice = item.product.price;
      for (var group in item.selectedOptions) {
        for (var option in group.options) {
          if (option.isSelected) itemOnePrice += option.price;
        }
      }
      originalTotal += itemOnePrice * item.quantity;
    }

    // Tiền giảm = Tổng gốc * (% / 100)
    return originalTotal * (discountPercent.value / 100);
  }

  // [SỬA] Hàm tính tổng tiền có tính đến mã giảm giá
  void _calculateTotalPrice() {
    double total = 0.0;

    for (var item in shoppingItems) {
      double itemOnePrice = item.product.price;
      for (var group in item.selectedOptions) {
        for (var groupOption in group.options) {
          if (groupOption.isSelected) {
            itemOnePrice += groupOption.price;
          }
        }
      }
      total += itemOnePrice * item.quantity;
    }

    // --- LOGIC GIẢM GIÁ ---
    if (isCouponApplied.value && discountPercent.value > 0) {
      // Trừ đi phần trăm giảm giá
      total = total * (1 - discountPercent.value / 100);
    }

    totalPrice.value = total;
  }

  // [MỚI] Hàm gọi API áp dụng mã giảm giá
  Future<void> applyCoupon(String code) async {
    try {
      // Thay đổi URL theo IP máy chủ của bạn
      final url = Uri.parse('http://10.0.2.2:5001/api/coupons/validate');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code': code}),
      );

      final resBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        discountPercent.value = resBody['discountPercent'];
        couponCode.value = resBody['code'];
        isCouponApplied.value = true;

        // Tính lại tiền ngay lập tức
        _calculateTotalPrice();

        Get.snackbar(
            "Thành công", "Đã áp dụng mã giảm ${discountPercent.value}%",
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        removeCoupon(); // Reset nếu mã sai
        Get.snackbar("Lỗi", resBody['message'] ?? "Mã không hợp lệ",
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      print(e);
      Get.snackbar("Lỗi mạng", "Không thể kết nối server",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // [MỚI] Hàm xóa mã giảm giá
  void removeCoupon() {
    couponCode.value = '';
    discountPercent.value = 0;
    isCouponApplied.value = false;
    _calculateTotalPrice(); // Tính lại tiền về giá gốc
  }

  void addToShopping(Product product,
      {List<OptionGroup>? options, String notes = '', int quantity = 1}) {
    var existingItem = shoppingItems.firstWhereOrNull((item) {
      bool isSameProduct = item.product.id == product.id;
      bool isSameOptions = _compareOptions(item.selectedOptions, options ?? []);
      return isSameProduct && isSameOptions;
    });

    if (existingItem != null) {
      existingItem.quantity += quantity;
      shoppingItems.refresh();
    } else {
      shoppingItems.add(ShoppingItemModel(
        product: product,
        quantity: quantity,
        selectedOptions: options ?? [],
        notes: notes,
      ));
    }

    _calculateTotalPrice();
  }

  void increaseQuantity(ShoppingItemModel item) {
    item.quantity++;
    shoppingItems.refresh();
    _calculateTotalPrice();
  }

  void decreaseQuantity(ShoppingItemModel item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      shoppingItems.remove(item);
    }
    shoppingItems.refresh();
    // Nếu giỏ hàng trống thì xóa luôn coupon cho hợp lý
    if (shoppingItems.isEmpty) {
      removeCoupon();
    } else {
      _calculateTotalPrice();
    }
  }

  removeShoppingItem(ShoppingItemModel item) {
    shoppingItems.remove(item);
    shoppingItems.refresh();
    if (shoppingItems.isEmpty) removeCoupon();
    _calculateTotalPrice();
  }

  bool _compareOptions(List<dynamic> list1, List<dynamic> list2) {
    if (list1.length != list2.length) return false;
    Set<String> selectedNames1 = {};
    for (var group in list1) {
      for (var opt in group.options) {
        if (opt.isSelected) selectedNames1.add(opt.name);
      }
    }
    Set<String> selectedNames2 = {};
    for (var group in list2) {
      for (var opt in group.options) {
        if (opt.isSelected) selectedNames2.add(opt.name);
      }
    }
    return selectedNames1.length == selectedNames2.length &&
        selectedNames1.containsAll(selectedNames2);
  }

  // [SỬA] Cập nhật hàm này để xóa cả Coupon
  void clearShopping() {
    shoppingItems.clear();
    removeCoupon(); // Reset coupon về 0
    totalPrice.value = 0.0;
  }

  String getOptionsString(List<OptionGroup> groups) {
    List<String> selectedDetails = [];
    for (var group in groups) {
      for (var option in group.options) {
        if (option.isSelected) {
          selectedDetails.add(option.name);
        }
      }
    }
    return selectedDetails.join(', ');
  }
}
