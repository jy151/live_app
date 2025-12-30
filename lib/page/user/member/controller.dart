import 'dart:ui';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/api/store/goods.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class MemberController extends GetxController {
  MemberState state = MemberState();

  RefreshController refreshController = RefreshController(initialRefresh: true);

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    refreshController.dispose();
    super.onClose();
  }

  Future<void> getList() async {
    var data = await GoodsApi.getGoodsList(state.page, state.limt);

    state.goodsList.addAll(data);
    if (data.length < state.limt) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  void onIndexChanged(int value) {
    state.currentIndex = value;
    update();
  }

  void onRefresh() async {
    state.page = 1;
    state.goodsList = [];
    await getList();
    refreshController.refreshCompleted();
  }

  void onLoading() async {
    state.page++;
    await getList();
    refreshController.loadComplete();
  }
}

class MemberState {
  var page = 0;
  var limt = 10;
  var goodsList = [];

  ///等级索引
  int currentIndex = 0;

  /// vip样式
  List vipStyles = [
    {"path": Assets.images.member.cardV1.path, "color": Color(0xff864F2B)},
    {"path": Assets.images.member.cardV2.path, "color": Color(0xff98a1bb)},
  ];
}
