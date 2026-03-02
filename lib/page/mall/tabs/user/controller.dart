import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/user.dart';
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
    if(authService.isLogin.value){
    var res = await UserApi.getUser();
    state.visitNum = res['visit_num'];
    state.unpaidCount = res['orderStatusNum']['unpaid_count'];
    state.unshippedCount = res['orderStatusNum']['unshipped_count'];
    state.receivedCount = res['orderStatusNum']['received_count'];
    state.evaluatedCount = res['orderStatusNum']['evaluated_count'];
    state.refundingCount = res['orderStatusNum']['refunding_count'];
    }


    update();
  }

  @override
  void onInit() async {
        if(authService.isLogin.value){
    var res = await UserApi.getUser();
    state.visitNum = res['visitNum'] ?? 0;
    state.unpaidCount = res['orderStatusNum']['unpaid_count'];
    state.unshippedCount = res['orderStatusNum']['unshipped_count'];
    state.receivedCount = res['orderStatusNum']['received_count'];
    state.evaluatedCount = res['orderStatusNum']['evaluated_count'];
    state.refundingCount = res['orderStatusNum']['refunding_count'];
     update();
    }
 

    super.onInit();
  }

  void toPoints() {
    Get.toNamed(AppRouters.mall_sale_points);
  }
}

class UserState {
  String unpaidCount = '0';
  String unshippedCount = '0';
  String receivedCount = '0';
  String evaluatedCount = '0';
  
  int visitNum = 0;
  String refundingCount = '0';

}
