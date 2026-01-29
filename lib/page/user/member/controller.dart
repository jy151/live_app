import 'dart:ui';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/api/store/member.dart';
import 'package:card_swiper/src/swiper_controller.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class MemberController extends GetxController {
  MemberState state = MemberState();

  RefreshController refreshController = RefreshController(initialRefresh: true);


  int levelIndex = 0;

  SwiperController? swiperController;

  @override
  void onInit() {
    swiperController = SwiperController();
    super.onInit();
  }

  @override
  void onClose() {
    refreshController.dispose();
    super.onClose();
  }

  Future<void> getMemberInfo() async {
    var data = await MemberApi.getMemberInfo();
    state.levelList = data['level_list'] ?? [];
    state.allLevels = state.levelList.map((e) => e['name']).toList();
    state.userInfo = data['user'] ?? {};
    

    ///设置当前等级
    var levelId = data['user']['level'];
    levelIndex = state.levelList.indexWhere((e) => e['id'] == levelId);

     Future.delayed(Duration(milliseconds: 100), () {
      swiperController!.move(levelIndex);
     });

    update();
 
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
    await getMemberInfo();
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

  var levelList = [];

  ///等级索引
  int currentIndex = 0;

  var userInfo = {};

  List<String> getNodeLabels() {
    // 获取第一个节点
    var one = (currentIndex - 1) < 0 ? '' : allLevels[(currentIndex - 1)];
    //第二个节点
    var two = allLevels[currentIndex];
    //第三个节点
    var three = (currentIndex + 1) >= allLevels.length
        ? ''
        : allLevels[(currentIndex + 1)];
    return [one, two, three];
  }

  var allLevels = [];
}
