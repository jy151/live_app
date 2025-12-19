import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class LiveListController extends GetxController {
  RefreshController refreshController = RefreshController(initialRefresh: true);
  LiveListState state = LiveListState();
  final Logger _logger = Logger();

  void onRefresh() async {
    try {
      state.page = 1;
      state.liveList.clear();
      await getLiveList();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e.toString(), "刷新失败");
    }
  }

  void onLoading() async {
    try {
      state.page++;
      await getLiveList();
      refreshController.loadComplete();
    } catch (e) {
      refreshController.loadFailed();
      showError(e, "加载失败");
    }
  }

  Future<void> getLiveList() async {
    try {
      var data = await LiveApi.getLiveList(
        state.page,
        state.limit,
        live_status: state.status,
      );
      if (data == null || data.isEmpty) {
        refreshController.loadNoData();
        return;
      }
      state.liveList.addAll(data);
      update();
    } catch (e) {
      showError(e, "获取直播列表失败");
    }
  }

  void changeStatus(int id) async {
    state.status = id;
    await refreshController.requestRefresh();
    update();
  }
}

class LiveListState {
  List liveList = [];
  int page = 1;
  int limit = 10;

  /// 直播状态
  int status = 100; // 100:全部直播, 101:正在直播, 102:即将开播, 103:直播回放
}
