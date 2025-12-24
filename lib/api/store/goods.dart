import 'package:live/utils/request.dart';

class GoodsApi {
  static final HttpService http = HttpService();

  /// 获取商品分类
  static Future getGoodsCategory() async {
    return await http.get('/api/category');
  }

  /// 获取商品列表
  /// [page] 页码
  /// [limit] 每页条数
  /// [cid] 一级分类ID
  /// [sid] 二级分类ID
  /// [tid] 三级分类ID
  static Future getGoodsList(
    page,
    limit, {
    int cid = 0,
    int sid = 0,
    int tid = 0,
  }) async {
    return await http.get(
      '/api/products',
      queryParameters: {
        'page': page,
        'limit': limit,
        'cid': cid == 0 ? null : cid,
        'sid': sid == 0 ? null : sid,
        'tid': tid == 0 ? null : tid,
      },
    );
  }

  /// 获取商品规格
  /// [id] 商品ID
  /// [type] 0正常1秒杀2砍价3拼团
  static Future getStoreSku(int id, String type) async {
    return await http.get('/api/v2/get_attr/${id}/$type');
  }

  static Future getStoreDetail(int id) async {
    return await http.get("/api/product/store/detail/$id");
  }
}
