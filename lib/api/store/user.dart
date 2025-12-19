import 'package:live/utils/request.dart';

class UserApi {
  static final HttpService http = HttpService();

  static Future getCurrentUser() async {
    return await http.get("/api/userinfo");
  }
}
