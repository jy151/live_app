import 'package:live/utils/request.dart';

class StoreSeckillApi {
  static HttpService http = HttpService();

  /// 获取秒杀商品列表
  static Future getIndex() async {
    return await http.get('/api/seckill/index');
  }

  /// 获取秒杀商品列表
  static Future getList(var status, int page, int limit) async {
    return await http.get(
      '/api/seckill/list/$status',
      queryParameters: {'page': page, 'limit': limit},
    );
  }
}
