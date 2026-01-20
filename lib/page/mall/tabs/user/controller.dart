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
  void init() async {
    await userService.syncUserInfo();
    update();
  }

  @override
  void onInit() async {
 

    super.onInit();
  }

  void toPoints() {
    Get.toNamed(AppRouters.mall_sale_points);
  }
}

class UserState {}
