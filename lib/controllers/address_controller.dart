import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class AddressController extends GetxController {
  var selectedAddress = "Chưa chọn địa chỉ".obs;
  var isLoading = false.obs;

  // Logic lấy vị trí hiện tại (GPS)
  Future<void> useCurrentLocation() async {
    isLoading.value = true;
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar("Lỗi", "Vui lòng bật định vị (GPS)");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar("Lỗi", "Vui lòng cấp quyền vị trí trong Cài đặt");
        return;
      }

      // Lấy tọa độ
      Position position = await Geolocator.getCurrentPosition();

      // Đổi tọa độ sang tên đường
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        // Ghép chuỗi địa chỉ: Số nhà, Đường, Quận, Thành phố
        String address = [
          place.street,
          place.subAdministrativeArea,
          place.administrativeArea
        ].where((e) => e != null && e.isNotEmpty).join(", ");

        selectedAddress.value = address;
        Get.snackbar("Thành công", "Đã cập nhật vị trí hiện tại");
      }
    } catch (e) {
      Get.snackbar("Lỗi", "Không thể lấy vị trí: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void setAddress(String newAddress) {
    selectedAddress.value = newAddress;
  }
}
