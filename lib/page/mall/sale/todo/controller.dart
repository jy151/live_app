import 'package:get/get.dart';
import 'package:live/api/store/sign.dart';
import 'package:live/api/store/user.dart';
import 'package:live/router/app_pages.dart';
import 'package:live/router/app_routers.dart';

class TodoController extends GetxController {
  final TodoState state = TodoState();

  @override
  void onInit() async {
    await getList();
    await getPointsRule();
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> getList() async {
    var month = "${DateTime.now().year}-${DateTime.now().month}";
    var data = await SignApi.getCalendar(month);
    state.continuousSignDays = data['continuousSignDays'];
    state.cumulativeSignDays = data['cumulativeSignDays'];
    state.checkSign = data['checkSign'];
    update();
  }

  Future<void> getPointsRule() async {
    var data = await UserApi.getPointsRule();
    state.pointsRule = data['content'];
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

  var pointsRule = "";
}
