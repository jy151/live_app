import 'package:get/get.dart';
import 'package:live/api/store/sign.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/service/user_service.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class SignInController extends GetxController {
  final SignInState state = SignInState();

  RefreshController refreshController = RefreshController(initialRefresh: true);
  UserService userService = Get.find<UserService>();
  @override
  void onInit() {
    super.onInit();
  }

  Future<void> getSignIn() async {
    try {
      EasyLoading.show();
      String month = '${DateTime.now().year}-${DateTime.now().month}';
      var data = await SignApi.getCalendar(month);

      state.signList = data['signList'];
      state.continuousSignDays = data['continuousSignDays'];
      state.cumulativeSignDays = data['cumulativeSignDays'];
      state.checkSign = data['checkSign'];
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取签到列表失败");
    }
  }

  /// 获取签到记录
  Future<void> getRecord() async {
    try {
      var data = await SignApi.getRecord(state.page, state.limit);
      state.list.addAll(data);
      if (data.length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
      update();
    } catch (e) {
      showError(e, "获取签到记录失败");
      refreshController.loadFailed();
    }
  }

  void signIn() async {
    if (state.checkSign) {
      return;
    }
    try {
      EasyLoading.show();
      await SignApi.signIn();
      await userService.syncUserInfo();
      EasyLoading.dismiss();
      await refreshController.requestRefresh();
    } catch (e) {
      showError(e, "签到失败");
    }
  }

  Future<void> onRefresh() async {
    try {
      state.page = 1;
      state.list = [];
      await getSignIn();
      await getRecord();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e, "刷新失败");
    }
  }

  Future<void> onLoading() async {
    state.page++;
    await getRecord();
  }
}

class SignInState {
  var signList = [];

  //累计签到
  var continuousSignDays = 0;

  //连续签到
  var cumulativeSignDays = 0;
  //是否已签到
  var checkSign = false;

  var list = [];

  var page = 1;
  var limit = 10;
}
