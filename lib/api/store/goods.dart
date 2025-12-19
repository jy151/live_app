import 'package:live/utils/request.dart';

class GoodsApi {
  static final HttpService http = HttpService();

  /// 获取商品分类
  static Future getGoodsCategory() async {
    return await http.get('/api/category');
  }
}
