import 'package:live/utils/request.dart';

class IntegralApi {
  static HttpService http = HttpService();

  static Future getList(int page, int limit) async {
    return await http.get('/api/integral/list?page=$page&limit=$limit');
  }

  static Future getDetail(int id) async {
    return await http.get('/api/store_integral/detail/$id');
  }
  static Future getCategory() async {
    return await http.get('/api/store_integral/category');
  }

}
