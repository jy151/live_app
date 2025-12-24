import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class FollowController extends GetxController {
  RefreshController refresherController = RefreshController(
    initialRefresh: true,
  );
  var state = FollowState();

  @override
  void onInit() {
    super.onInit();
  }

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
}

class FollowState {
  var page = 1;
  var limit = 10;
  var list = [];
}
