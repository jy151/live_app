import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';

class UserController extends GetxController {
  AuthService authService = Get.find();
  UserService userService = Get.find();

  UserState state = UserState();

  Logger logger = Logger();
  // void init() {
  //   final token = authService.getToken();
  //   state.isLogin = token != null;
  //   logger.d("isLogin: ${state.isLogin}");
  //   update();
  // }

  @override
  void onInit() async {
    await userService.syncUserInfo();

    super.onInit();
  }

  void toPoints() {
    Get.toNamed(AppRouters.mall_sale_points);
  }
}

class UserState {}
