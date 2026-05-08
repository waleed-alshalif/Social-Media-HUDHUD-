import 'package:get/get.dart';
import '../controller/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // ✅ حقن الكنترولر ليتم العثور عليه بواسطة Get.find
    Get.lazyPut<HomeController>(() => HomeController());
  }
}