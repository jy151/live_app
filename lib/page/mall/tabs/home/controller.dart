import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/api/store/common.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';

class HomeController extends GetxController {
  HomeState state = HomeState();

  RefreshController refreshController = RefreshController(initialRefresh: true);
  final Logger _logger = Logger();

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
      await getGoodsCategory();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e.toString(), "刷新失败");
    }
  }

  Future<void> getHomeData() async {
    // 主页轮播
    state.banner = await CommonApi.getCarouselList(type: '1');
    state.liveBanner = await CommonApi.getCarouselList(type: '2');
    update();
  }

  Future<void> getGoodsCategory() async {
    state.goodsCategory = await GoodsApi.getGoodsCategory();
    state.goodsCategory.insert(0, {'cate_name': '全部', 'select': true});
    // 默认选中第一个
    state.goodsCategory[0]['select'] = true;
    update();
  }

  /// 切换商品分类
  void onChangeGoodsCategory(int index) {
    for (var item in state.goodsCategory) {
      item['select'] = false;
    }
    state.goodsCategory[index]['select'] = true;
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

  List liveBanner = [];

  List goodsCategory = [];
}
