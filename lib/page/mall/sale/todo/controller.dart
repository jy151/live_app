import 'package:get/get.dart';
import 'package:live/api/store/sign.dart';
import 'package:live/router/app_pages.dart';
import 'package:live/router/app_routers.dart';

class TodoController extends GetxController {
  final TodoState state = TodoState();

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> getList() async {
    var month = "${DateTime.now().month}-${DateTime.now().day}";
    var data = await SignApi.getCalendar(month);
    state.continuousSignDays = data['continuousSignDays'];
    state.cumulativeSignDays = data['cumulativeSignDays'];
    state.checkSign = data['checkSign'];
    update();
  }

  void toSignIn() {
    Get.toNamed("${Get.currentRoute}/signIn");
  }
}

class TodoState {
  var continuousSignDays = 0;
  var cumulativeSignDays = 0;
  var checkSign = false;
}
