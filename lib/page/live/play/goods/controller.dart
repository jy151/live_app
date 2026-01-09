import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/page/live/play/cart/view.dart';
import 'package:live/page/live/play/cart/controller.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class LivePlayGoodsController extends GetxController {
  final state = LivePlayGoodsState();
  final _logger = Logger();
  final RefreshController refreshController = RefreshController(
    initialRefresh: true,
  );

  Future<void> init(int topGoodsId, int liveId) async {
    state.topGoodsId = topGoodsId;
    state.liveId = liveId;
    state.page = 1;
    onRefresh();

    update();
  }

  Future<void> getList() async {
    /// 获取直播间商品
    var data = await LiveApi.getLiveGoodsList(
      liveId: state.liveId,
      page: state.page,
      limit: state.limit,
      keyword: state.keyword,
    );
    _logger.d(data);
    state.list.addAll(data['list']);
    if (data['list'].length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  ///显示购物车
  void showCart() async {
    await showAppBottomSheet(
      Get.context!,
      LivePlayCartView(),
      initController: () async {
        await Get.find<LivePlayCartController>().init();
      },
    );
  }

  void onRefresh() async {
    state.page = 1;
    state.list.clear();
    await getList();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }

  void toGoodsDetail(item) {}
}

class LivePlayGoodsState {
  var topGoodsId = -1;
  var liveId = 0;
  var list = [];

  var keyword = "";
  var page = 1;
  var limit = 10;
}
