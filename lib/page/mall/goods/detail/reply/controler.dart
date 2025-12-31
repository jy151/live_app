import 'package:get/get.dart';
import 'package:live/api/store/reply.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class ReplyController extends GetxController {
  var id = 0;
  var list = [];
  var page = 1;
  var limit = 10;
  var type = 0;
  var config = {};
  final RefreshController refreshController = RefreshController(
    initialRefresh: true,
  );
  @override
  void onInit() {
    id = Get.arguments['id'];
    super.onInit();
  }

  Future<void> getConfig() async {
    var data = await ReplyApi.getReplyConfig(goodsId: id);
    config = data;
    update();
  }

  Future<void> getList() async {
    var data = await ReplyApi.getReplyList(
      page,
      limit,
      goodsId: id,
      type: type,
    );
    if (data.length < limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    list.addAll(data);
    update();
  }

  void onRefresh() async {
    page = 1;
    list.clear();
    await getList();
    await getConfig();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    page++;
    await getList();
  }

  void changeType(int i) async {
    type = i;
    await refreshController.requestRefresh();
  }
}
