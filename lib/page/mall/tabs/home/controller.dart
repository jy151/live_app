import 'package:get/get.dart';

class HomeController extends GetxController {
  HomeState state = HomeState();

  void onSwiperIndexChanged(int index) {
    state.swiperIndex = index;
    update();
  }

  void onChangeLiveSwiperIndex(int index) {
    state.liveSwiperIndex = index;
    update();
  }
}

class HomeState {
  //顶部轮播图指示器
  int swiperIndex = 0;
  //直播专场轮播图指示器
  int liveSwiperIndex = 0;
  //分类列表 Id



}
