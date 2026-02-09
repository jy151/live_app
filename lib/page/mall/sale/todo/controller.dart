import 'package:get/get.dart';
import 'package:live/api/store/sign.dart';
import 'package:live/api/store/user.dart';
import 'package:live/router/app_pages.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';

class TodoController extends GetxController {
  final TodoState state = TodoState();
  UserService userService = Get.find();

  @override
  void onInit() async {
    await getList();
    await getPointsRule();
    await getUserTask();
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> init() async {
     await getList();
    await getPointsRule();
    await getUserTask();
   await  userService.syncUserInfo();
  }

  Future<void> getList() async {
    var month = "${DateTime.now().year}-${DateTime.now().month}";
    var data = await SignApi.getCalendar(month);
    state.continuousSignDays = data['continuousSignDays'];
    state.cumulativeSignDays = data['cumulativeSignDays'];
    state.checkSign = data['checkSign'];
    update();
  }

  Future<void> getUserTask() async {
    var data = await UserApi.getUserTask();
    ///视频和答题
    state.questionComplete = data['is_task'] == 1;
    state.videoComplete = data['is_video'] == 1;
    state.signComplete = data['is_sign'] == 1;
    state.visiblePull =data['pull'] == 1;
    state.visibleVideo = data['video'] == 1;
    state.visibleTask = data['task'] == 1;
    update();
  }

  Future<void> getPointsRule() async {
    var data = await UserApi.getPointsRule();
    state.pointsRule = data['content'];
    update();
  }

  void toSignIn() async {
    if(state.signComplete) {
      return;
    }
    await  Get.toNamed("${Get.currentRoute}/signIn");
     await init();
  }
}

class TodoState {
  var continuousSignDays = 0;
  var cumulativeSignDays = 0;
  var checkSign = false;

  var pointsRule = "";

  var videoComplete = false;
  var questionComplete = false;
  var signComplete = false;


  var visibleVideo= false;
  var visibleTask= false;
  var visiblePull= false;

}
