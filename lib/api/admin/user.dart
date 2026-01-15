import 'package:get/get.dart';
import 'package:live/utils/request.dart';
import 'package:live/service/user_service.dart';

class UserApi {
  static HttpService _http = HttpService();

  static Future getUser() async {
    return await _http.get("/api/store/user/info/${Get.find<UserService>().user.value.uid}");
  }
}
