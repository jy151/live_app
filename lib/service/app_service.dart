import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:fluwx/fluwx.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/address.dart';
import 'package:live/config/app_config.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppService extends GetxService {
  var apply = false.obs; //是否是审批模式
  static AppService get to => Get.find();
  late Box box;
  late Fluwx fluwx;
  Logger logger = Logger();

  Future<AppService> init() async {
 
    box = await Hive.openBox('app_box');
    box.listenable(keys: ['is_first_use']).addListener(() async {
      if (isFirstUse()) {
        // await initWxSdk();
        await initCityData();
      }
    });
    if (!isFirstUse()) {
      await initWxSdk();
      await initCityData();
    }

    return this;
  }

  Future<void> initWxSdk() async {
   fluwx = Fluwx();

    var isInitWxSdk = await fluwx.registerApi(appId: AppConfig.wxAppId,universalLink: "https://home.wangtuomall.com/live/wechat/",
    doOnIOS: true,
      doOnAndroid: true

    );
    var result = await fluwx.isWeChatInstalled;
    logger.i("是否安装微信${result},是否初始化微信SDK${isInitWxSdk}");
  }

  //判断是否初次使用 APP
  bool isFirstUse() {
    return !box.containsKey('is_first_use'); //TODO 测试阶段每次都当做初次使用
  }

  //设置是否初次使用 APP
  Future<void> setIsFirstUse() async {
    await box.put('is_first_use', 1);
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

  ///存储搜索历史
  setSearchHistory(String keyword) {
    var history = box.get('search_history') ?? [];
    history.add(keyword);
    history = history.toSet().toList();
    box.put('search_history', history);
  }

  ///获取搜索历史
  getSearchHistory() {
    return box.get('search_history') ?? [];
  }

  void clearSearchHistory() {
    box.delete('search_history');
  }

  
}
