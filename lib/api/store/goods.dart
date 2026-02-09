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
    storeId,
    keyword,
    store_label_id,
  }) async {
    return await http.get(
      '/api/products',
      queryParameters: {
        'page': page,
        'limit': limit,
        'cid': cid == 0 ? null : cid,
        'sid': sid == 0 ? null : sid,
        'tid': tid == 0 ? null : tid,
        'store_id': storeId,
        'store_label_id': store_label_id,
        'keyword': keyword,
      },
    );
  }

  /// 获取商品规格
  /// [id] 商品ID
  /// [type] 0正常1秒杀2砍价3拼团
  static Future getStoreSku(int id, String type, {storeId}) async {
    return await http.get(
      '/api/v2/get_attr/${id}/$type',
      queryParameters: {'store_id': storeId},
    );
  }

  /// 获取商品详情
  static Future getGoodsDetail(int id, {storeId}) async {
    return await http.get(
      "/api/product/store/detail/$id",
      queryParameters: {'store_id': storeId},
    );
  }

  static Future getStoreDetailActivity(int id, {storeId, unique}) async {
    return await http.get(
      "/api/product/detail/activity/$id",
      queryParameters: {'store_id': storeId, 'unique': unique},
    );
  }

  static Future getSeckillDetail(int id, {timeId}) async {
    return await http.get(
      "/api/seckill/detail/$id",
      queryParameters: {'time_id': timeId},
    );
  }

  static Future getVisitList({required int page, required int limit}) async {
    return await http.get(
      '/api/user/visit_list',
      queryParameters: {'page': page, 'limit': limit},
    );
  }
}
