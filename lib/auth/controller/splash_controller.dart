import 'package:chatflow/utils/local_storage.dart';
import 'package:chatflow/utils/routes.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  checkLogin() async {
    final userId = await LocalStorage.getUserId();
    Future.delayed(
      const Duration(seconds: 3),
      () => (userId != "" && userId != "0") ? Get.offAllNamed(Routes.dashboard) : Get.offAllNamed(Routes.signInScreen),
    );
  }

  @override
  void onInit() {
    super.onInit();
    checkLogin();
  }
}
