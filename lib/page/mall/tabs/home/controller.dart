import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/common.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class HomeController extends GetxController {
  HomeState state = HomeState();

  RefreshController refreshController = RefreshController(initialRefresh: true);
  Logger _logger = Logger();

  @override
  void onInit() {
    super.onInit();
  }

  void onSwiperIndexChanged(int index) {
    state.swiperIndex = index;
    update();
  }

  void onChangeLiveSwiperIndex(int index) {
    state.liveSwiperIndex = index;
    update();
  }

  ///刷新
  void onRefresh() async {
    try {
      await getHomeData();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e.toString(), "刷新失败");
    }
  }

  Future<void> getHomeData() async {
    var data = await CommonApi.getHomeData();
    _logger.d(data);
    state.banner = data['banner'];
    update();
  }
}

class HomeState {
  //顶部轮播图指示器
  int swiperIndex = 0;
  //直播专场轮播图指示器
  int liveSwiperIndex = 0;
  //分类列表 Id
  List banner = [];
}
