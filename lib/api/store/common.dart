import 'package:live/utils/request.dart';

class CommonApi {
  static HttpService http = HttpService();

  static Future getHomeData() async {
    return await http.get('/api/index');
  }
}
