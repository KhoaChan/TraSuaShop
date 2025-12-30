import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:milktea_shop/models/product.dart';
import 'package:milktea_shop/models/category_model.dart'; // Import model Category
// ... các import khác của bạn

class ApiService {
  // Thay đổi URL theo máy của bạn (10.0.2.2 cho Android Emulator)
  static const String baseUrl = "http://10.0.2.2:5001/api";


  static Future<List<CategoryModel>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);

        return body.map((item) => CategoryModel.fromJson(item)).toList();
      } else {
        print("Lỗi tải danh mục: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Exception fetchCategories: $e");
      return [];
    }
  }

  // Giữ nguyên hàm fetchProducts cũ của bạn
  static Future<List<Product>> fetchProducts() async {
    // ... code cũ ...
    // Để tránh lỗi context, mình viết lại ngắn gọn ở đây nếu bạn cần
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => Product.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
