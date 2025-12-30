import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/models/category_model.dart';
import 'package:milktea_shop/models/item_option.dart';
import '../services/api_service.dart';
import 'package:milktea_shop/models/shopping_item_model.dart';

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
  var shoppingItems = <ShoppingItemModel>[].obs;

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
  var totalPrice = 0.0.obs;

  int get count => shoppingItems.fold(0, (sum, item) => sum + item.quantity);

  void _calculateTotalPrice() {
    double total = 0.0;

    for (var item in shoppingItems) {
      double itemOnePrice = item.product.price; // Giá gốc

      // Cộng thêm giá các Option (Topping, Size...) đã chọn
      for (var group in item.selectedOptions) {
        for (var option in group.options) {
          if (option.isSelected) {
            itemOnePrice += option.price;
          }
        }
      }

      // Cộng vào tổng: Giá 1 ly (đã kèm topping) * Số lượng
      total += itemOnePrice * item.quantity;
    }

    // Cập nhật biến quan sát (Obs) để UI tự nhảy số
    totalPrice.value = total;
  }

  void addToShopping(Product product,
      {List<OptionGroup>? options, String notes = '', int quantity = 1}) {
    // Tìm xem trong giỏ đã có món nào Y HỆT chưa (Cùng ID + Cùng Options)
    var existingItem = shoppingItems.firstWhereOrNull((item) {
      bool isSameProduct = item.product.id == product.id;
      // Hàm so sánh Option tự viết (Xem bên dưới)
      bool isSameOptions = _compareOptions(item.selectedOptions, options ?? []);
      return isSameProduct && isSameOptions;
    });

    if (existingItem != null) {
      // Nếu đã có món y hệt -> Chỉ tăng số lượng
      existingItem.quantity += quantity;
      shoppingItems.refresh(); // Cập nhật UI
    } else {
      // Nếu khác Option -> Thêm dòng mới
      // Phải clone options để tránh tham chiếu biến
      shoppingItems.add(ShoppingItemModel(
        product: product,
        quantity: quantity,
        selectedOptions: options ?? [], // Lưu option vào model
        notes: notes,
      ));
    }

    // Tính lại tổng tiền ngay
    _calculateTotalPrice();
  }

// 2. Hàm tăng số lượng (Dùng cho nút + ở CartScreen)
  void increaseQuantity(ShoppingItemModel item) {
    item.quantity++;
    shoppingItems.refresh();
    _calculateTotalPrice();
  }

  // 3. Hàm giảm số lượng
  void decreaseQuantity(ShoppingItemModel item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      shoppingItems.remove(item);
    }
    shoppingItems.refresh();
    _calculateTotalPrice();
  }

  removeShoppingItem(ShoppingItemModel item) {
    shoppingItems.remove(item);
    shoppingItems.refresh();
    _calculateTotalPrice();
  }

  // 4. Hàm so sánh Option (Helper)
  bool _compareOptions(List<dynamic> list1, List<dynamic> list2) {
    if (list1.length != list2.length) return false;

    // Gom tất cả tên option đã chọn của list 1 vào 1 Set
    Set<String> selectedNames1 = {};
    for (var group in list1) {
      for (var opt in group.options) {
        if (opt.isSelected) selectedNames1.add(opt.name);
      }
    }

    // Gom tất cả tên option đã chọn của list 2 vào 1 Set
    Set<String> selectedNames2 = {};
    for (var group in list2) {
      for (var opt in group.options) {
        if (opt.isSelected) selectedNames2.add(opt.name);
      }
    }

    // So sánh 2 Set có giống nhau hoàn toàn không
    return selectedNames1.length == selectedNames2.length &&
        selectedNames1.containsAll(selectedNames2);
  }

  // 5. Hàm xóa sạch giỏ hàng (Dùng khi Đăng xuất)
  void clearShopping() {
    shoppingItems.clear();
    totalPrice.value = 0.0;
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
