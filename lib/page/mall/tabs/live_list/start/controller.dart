import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:live/router/app_routers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class LiveListStartController extends GetxController {
  var refreshController = RefreshController();
  var state = LiveListStartState();
  Future<void> init() async {
    state.page = 1;
    state.liveAnchorList = [];
    await getLiveAnchorList();
  }

  Future<void> getLiveAnchorList() async {
    var list = await LiveApi.getLiveAnchorList(
      page: state.page,
      limit: state.limit,
    );
    state.liveAnchorList.addAll(list);
    if (list.length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void toPreview(item) {
    Get.toNamed(
      AppRouters.live_play,
      arguments: {
        'id': item['id'], //测试id
        'isAnchor': true,
      },
    );
  }

  void onLoading() async {
    state.page++;
    await getLiveAnchorList();
  }
}

class LiveListStartState {
  var page = 1;
  var limit = 20;
  var liveAnchorList = [];
}
