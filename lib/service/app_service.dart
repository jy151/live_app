import 'package:get/get.dart';
import 'package:hive/hive.dart';

class AppService extends GetxService {
  late Box box;
  Future<AppService> init() async {
    box = await Hive.openBox('app_box');
    return this;
  }

  //判断是否初次使用 APP
  bool isFirstUse() {
    return box.get('is_first_use', defaultValue: true);
  }

  //设置是否初次使用 APP
  void setIsFirstUse(bool value) {
    box.put('is_first_use', value);
  }
}
