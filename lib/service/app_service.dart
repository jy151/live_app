import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:live/api/store/address.dart';

class AppService extends GetxService {
  late Box box;

  Future<AppService> init() async {
    box = await Hive.openBox('app_box');
    await initCityData();
    return this;
  }

  //判断是否初次使用 APP
  bool isFirstUse() {
    return !box.containsKey('is_first_use'); //TODO 测试阶段每次都当做初次使用
    // return true;
  }

  //设置是否初次使用 APP
  void setIsFirstUse() {
    box.put('is_first_use', 1);
  }

  ///存储城市数据
  initCityData() async {
    if (box.containsKey('city_data')) {
      return;
    }
    var data = await AddressApi.getCityData();
    box.put('city_data', data);
  }

  ///获取城市数据
  getCityData() {
    return box.get('city_data');
  }
}
