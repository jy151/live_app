import 'package:live/utils/request.dart';

class UserApi {
  static HttpService _http = HttpService();

  static Future getUser() async {
    return await _http.get("/storeapi/user/user");
  }
}
