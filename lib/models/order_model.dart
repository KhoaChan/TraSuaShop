class OrderModel {
  final String id;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final List<OrderItem> items;
  final double totalAmount; // Giá gốc
  final String status;
  final DateTime createdAt;
  final String notes;

  // --- CÁC TRƯỜNG MỚI CHO COUPON ---
  final String couponCode;
  final double discountAmount;
  final double finalAmount; // Giá thực trả

  OrderModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.notes = '',
    this.couponCode = '',
    this.discountAmount = 0.0,
    this.finalAmount = 0.0,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id'] ?? json['id'] ?? '',
      customerName: json['customerName'] ?? 'Khách lẻ',
      customerPhone: json['phone'] ?? json['customerPhone'] ?? '',
      customerAddress: json['address'] ?? json['customerAddress'] ?? '',
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],

      // Chuyển đổi an toàn sang double (tránh lỗi int is not subtype of double)
      totalAmount: (json['totalAmount'] is num)
          ? (json['totalAmount'] as num).toDouble()
          : 0.0,

      status: json['status'] ?? 'Pending',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      notes: json['notes'] ?? '',

      // --- 1. Map Coupon Code ---
      couponCode: json['couponCode'] ?? '',

      // --- 2. Map Discount Amount (Số tiền giảm) ---
      discountAmount: (json['discountAmount'] is num)
          ? (json['discountAmount'] as num).toDouble()
          : 0.0,

      // --- 3. Map Final Amount (Giá thực trả) ---
      // Logic: Nếu server trả về finalAmount thì lấy, nếu không (đơn cũ) thì lấy totalAmount
      finalAmount: (json['finalAmount'] is num)
          ? (json['finalAmount'] as num).toDouble()
          : (json['totalAmount'] is num)
              ? (json['totalAmount'] as num).toDouble()
              : 0.0,
    );
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final String options; // Luôn luôn là String để hiển thị
  final String notes;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.options,
    this.notes = '',
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    // --- LOGIC XỬ LÝ ĐA NĂNG ĐỂ BẮT MỌI KIỂU DỮ LIỆU ---
    String parsedOptions = '';

    try {
      var rawOptions = json['options'];

      if (rawOptions == null) {
        parsedOptions = '';
      }
      // Trường hợp 1: Nó là String (Dữ liệu mới)
      else if (rawOptions is String) {
        parsedOptions = rawOptions;
      }
      // Trường hợp 2: Nó là List (Dữ liệu cũ hoặc do format lạ)
      else if (rawOptions is List) {
        // Thử ép kiểu từng phần tử thành String và nối lại
        parsedOptions = rawOptions.map((e) => e.toString()).join(', ');
      }
      // Trường hợp 3: Nó là Map (Lỗi cấu trúc)
      else {
        parsedOptions = rawOptions.toString();
      }
    } catch (e) {
      print("Lỗi parse options: $e");
      parsedOptions = '';
    }
    // ---------------------------------------------------

    return OrderItem(
      productId: json['productId'] ?? json['product'] ?? '',
      productName: json['productName'] ?? json['name'] ?? 'Sản phẩm',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      options: parsedOptions, // Gán kết quả đã xử lý vào đây
      notes: json['notes'] ?? json['note'] ?? '',
    );
  }
}
