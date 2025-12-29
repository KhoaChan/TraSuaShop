import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:milktea_shop/features/shipping_address/repositories/address_repository.dart';

class AddressController extends GetxController {
  // Biến lưu địa chỉ hiển thị trên màn hình
  var selectedAddress = ''.obs;
  var isLoading = false.obs;

  final AddressRepository _addressRepository = AddressRepository();

  @override
  void onInit() {
    super.onInit();
    loadDefaultAddress();
  }

  // 1. Tải địa chỉ mặc định từ Repository (nếu có)
  void loadDefaultAddress() {
    try {
      final addresses = _addressRepository.getAddresses();
      final defaultAddr = addresses.firstWhereOrNull((addr) => addr.isDefault);
      if (defaultAddr != null) {
        selectedAddress.value = defaultAddr.fullAddress;
      } else {
        selectedAddress.value = "Chưa có địa chỉ";
      }
    } catch (e) {
      selectedAddress.value = "Chưa có địa chỉ";
    }
  }

  // 2. Logic lấy vị trí hiện tại (GPS)
  Future<void> useCurrentLocation() async {
    isLoading.value = true;
    try {
      // Kiểm tra quyền
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar("Lỗi", "Vui lòng bật định vị (GPS) trên điện thoại");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar("Lỗi", "Quyền truy cập vị trí bị từ chối");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar("Lỗi", "Quyền vị trí bị chặn vĩnh viễn. Hãy mở Cài đặt để cấp quyền.");
        return;
      }

      // Lấy tọa độ hiện tại
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Đổi tọa độ sang tên đường (Reverse Geocoding)
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        // Ghép thành chuỗi địa chỉ đẹp
        String address = [
          place.street,
          place.subAdministrativeArea, // Quận/Huyện
          place.administrativeArea,    // Tỉnh/Thành
        ].where((element) => element != null && element.isNotEmpty).join(", ");
        
        selectedAddress.value = address;
        Get.snackbar("Thành công", "Đã cập nhật vị trí hiện tại");
      }
    } catch (e) {
      Get.snackbar("Lỗi", "Không lấy được vị trí: $e");
    } finally {
      isLoading.value = false;
    }
  }
}