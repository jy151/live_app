import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/message.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class MessageController extends GetxController {
  var state = MessageState();
  var refreshController = RefreshController(initialRefresh: true);

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> getMessageList() async {
    try {
      var data = await MessageApi.getMessageList(
        page: state.page,
        limit: state.limit,
      );
      state.system = data['system'].isEmpty ? {} : data['system'];
      state.list.addAll(data['service'].isEmpty ? [] : data['service']);

      if (data['service'].length < state.limit) {
        refreshController.loadNoData();
      } else {
        refreshController.loadComplete();
      }
      update();
    } catch (e) {
      refreshController.loadFailed();
      showError(e, "加载失败");
    }
  }

  void onLoading() async {
    state.page++;
    await getMessageList();
  }

  void onRefresh() async {
    try {
      state.page = 1;
      state.list.clear();
      await getMessageList();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
    }
  }

  void toChat(item) {
    Get.toNamed(AppRouters.mall_chat, arguments: {'to_uid': item['to_uid']});
  }
}

class MessageState {
  var list = [];
  var page = 1;
  var limit = 10;

  var system = {};
}
