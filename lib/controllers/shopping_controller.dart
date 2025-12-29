import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/models/category_model.dart';
import 'package:milktea_shop/models/item_option.dart';
import '../services/api_service.dart';

// Model phụ cho giỏ hàng
class ShoppingItem {
  final Product product;
  int quantity;
  List<OptionGroup> selectedOptions;
  String notes;
  double discountPercentage;

  ShoppingItem({
    required this.product,
    this.quantity = 1,
    this.selectedOptions = const [],
    this.notes = '',
    this.discountPercentage = 0,
  });
}

class ShoppingController extends GetxController {
  // ==================================================
  // PHẦN 1: QUẢN LÝ DANH SÁCH SẢN PHẨM
  // ==================================================
  var products = <Product>[].obs;
  var filteredProducts = <Product>[].obs;
  var isLoading = true.obs;

  // SỬA: Dùng selectedCategoryId thay vì selectedCategory
  var selectedCategoryId = 'ALL'.obs;
  var categories = <CategoryModel>[].obs;

  final _storage = GetStorage();
  List<dynamic> _favoriteIds = [];

  @override
  void onInit() {
    super.onInit();
    _favoriteIds = _storage.read<List>('favorites') ?? [];
    fetchInitialData();
  }

  // SỬA: Hàm này gọi Future.wait, nên các hàm con PHẢI trả về Future
  void fetchInitialData() async {
    isLoading(true);
    try {
      await Future.wait([
        fetchCategories(), // Hàm này phải trả về Future
        fetchProducts(), // Hàm này phải trả về Future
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
      // Fallback nếu lỗi: Vẫn hiện nút Tất cả
      categories.assignAll([CategoryModel(id: 'ALL', name: 'Tất cả')]);
    }
  }

  // SỬA: Đổi từ void -> Future<void>
  Future<void> fetchProducts() async {
    try {
      var list = await ApiService.fetchProducts();
      if (list.isNotEmpty) {
        // Map trạng thái yêu thích
        var mappedList = list.map((p) {
          if (_favoriteIds.contains(p.id)) {
            // Copy thủ công để gán isFavorite = true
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
        // Lọc lại theo category đang chọn
        filterByCategory(selectedCategoryId.value);
      }
    } catch (e) {
      print("Lỗi tải sản phẩm: $e");
    }
  }

  // Hàm lọc danh mục
  void filterByCategory(String categoryId) {
    selectedCategoryId.value = categoryId;
    print("Filter clicked: $categoryId"); // Debug log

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

  // --- Hàm Thả Tim (Giữ nguyên logic cũ) ---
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
  // PHẦN 2: QUẢN LÝ GIỎ HÀNG (GIỮ NGUYÊN)
  // ==================================================
  var shoppingItems = <ShoppingItem>[].obs;
  var totalPrice = 0.0.obs;

  int get count => shoppingItems.fold(0, (sum, item) => sum + item.quantity);

  void addToShopping(Product product,
      {List<OptionGroup> options = const [],
      String notes = '',
      int quantity = 1}) {
    bool found = false;
    for (var item in shoppingItems) {
      if (item.product.id == product.id &&
          _areOptionsEqual(item.selectedOptions, options)) {
        item.quantity += quantity;
        found = true;
        break;
      }
    }

    if (!found) {
      shoppingItems.add(ShoppingItem(
        product: product,
        quantity: quantity,
        selectedOptions: options,
        notes: notes,
      ));
    }

    shoppingItems.refresh();
    updateTotal();

    if (!Get.isSnackbarOpen) {
      Get.snackbar("Thành công", "Đã thêm ${product.name} vào giỏ",
          duration: const Duration(seconds: 1),
          snackPosition: SnackPosition.TOP);
    }
  }

  bool _areOptionsEqual(List<OptionGroup> list1, List<OptionGroup> list2) {
    if (list1.length != list2.length) return false;
    String str1 = list1
        .map((g) =>
            g.options.where((o) => o.isSelected).map((o) => o.name).join())
        .join();
    String str2 = list2
        .map((g) =>
            g.options.where((o) => o.isSelected).map((o) => o.name).join())
        .join();
    return str1 == str2;
  }

  void updateTotal() {
    double total = 0.0;
    for (var item in shoppingItems) {
      double itemPrice = item.product.price;
      for (var group in item.selectedOptions) {
        for (var option in group.options) {
          if (option.isSelected) itemPrice += option.price;
        }
      }
      double lineTotal = itemPrice * item.quantity;
      if (item.discountPercentage > 0) {
        lineTotal = lineTotal * (1 - item.discountPercentage / 100);
      }
      total += lineTotal;
    }
    totalPrice.value = total;
  }

  void decreaseQuantity(ShoppingItem item) {
    final index = shoppingItems.indexOf(item);
    if (index != -1) {
      if (shoppingItems[index].quantity > 1) {
        shoppingItems[index].quantity--;
      } else {
        shoppingItems.removeAt(index);
      }
      shoppingItems.refresh();
      updateTotal();
    }
  }

  void removeFromShopping(ShoppingItem item) {
    shoppingItems.remove(item);
    shoppingItems.refresh();
    updateTotal();
  }

  void clearShopping() {
    shoppingItems.clear();
    totalPrice.value = 0;
  }

  String getOptionsString(List<OptionGroup> groups) {
    List<String> selectedDetails = [];

    for (var group in groups) {
      for (var option in group.options) {
        if (option.isSelected) {
          // Chỉ lấy tên option, hoặc kèm giá nếu muốn
          // Ví dụ: "Size L" hoặc "Trân châu đen (+5k)"
          selectedDetails.add(option.name);
        }
      }
    }
    return selectedDetails.join(', '); // Nối lại bằng dấu phẩy
  }
}
