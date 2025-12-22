import 'package:live/utils/request.dart';

class CommonApi {
  static HttpService http = HttpService();

  static Future getHomeData() async {
    return await http.get('/api/index');
  }

  static Future getIndexData() async {
    return await http.get('/api/getIndexData');
  }

  static Future getCarouselList({String type = '1'}) async {
    return await http.get('/api/carouselList/${type}');
  }
}
