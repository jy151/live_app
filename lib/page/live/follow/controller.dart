import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class FollowController extends GetxController {
  RefreshController refresherController = RefreshController(
    initialRefresh: true,
  );
  var state = FollowState();

  Future<void> getList() async {
    var data = await LiveApi.getMyFollowsList(
      page: state.page,
      limit: state.limit,
    );
    state.list.addAll(data);
    if (data.length < state.limit) {
      refresherController.loadNoData();
    } else {
      refresherController.loadComplete();
    }
    update();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }

  void onRefresh() async {
    state.page = 1;
    state.list = [];
    await getList();
    refresherController.refreshCompleted();
  }

  /// 取消关注
  void unFollowLive(int id) async {
    //TODO 取消关注 报错需要后端查看
    await LiveApi.followTheAnchor(id: id, status: 0);
    refresherController.requestRefresh();
    Get.back();
    update();
  }
}

class FollowState {
  var page = 1;
  var limit = 10;
  var list = [];
}
