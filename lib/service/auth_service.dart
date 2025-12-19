import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:live/service/user_service.dart';

class AuthService extends GetxService {
  RxBool isLogin = false.obs;
  late Box box;
  Future<AuthService> init() async {
    box = await Hive.openBox('auth_box');
    isLogin.value = getToken() != null;

    /// 监听token和过期时间
    box.listenable(keys: ['token', 'expiresTime']).addListener(() {
      isLogin.value = getToken() != null;
    });
    return this;
  }

  /// 保存token
  /// [token] 令牌
  /// [expiresTime] 过期时间 秒
  void saveToken(String token, int expiresTime) {
    box.put('token', token);
    box.put('expiresTime', expiresTime);
  }

  /// 获取token
  /// [return] 令牌
  String? getToken() {
    // 如果过期返回空
    if (getExpiresTime() == null ||
        getExpiresTime()! < DateTime.now().millisecondsSinceEpoch / 1000) {
      box.delete('token');
      box.delete('expiresTime');
      return null;
    }
    return box.get('token');
  }

  int? getExpiresTime() {
    return box.get('expiresTime', defaultValue: 0);
  }

  /// 退出登录
  void logout() async {
    final UserService userService = Get.find<UserService>();
    await userService.clear();
    await box.delete('token');
    await box.delete('expiresTime');
  }
}
