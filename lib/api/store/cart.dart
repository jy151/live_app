import 'package:live/utils/request.dart';

class CartApi {
  static final HttpService http = HttpService();

  /// 设置购物车数量
  /// @param product_id 商品ID
  /// @param num 数量
  /// @param unique 唯一标识
  /// @param type 类型 1: 购物车 2: 立即购买
  /// @return
  static Future setCartNumV2({
    required int productId,
    required int num,
    String? unique,
    int? type,
  }) async {
    return http.post(
      '/api/v2/set_cart_num',
      data: {
        "product_id": productId,
        "num": num,
        "type": type,
        "unique": unique,
      },
    );
  }

  ///购物车数量统计
  /// @return
  static Future getCartCount({int numType = 0, storeId}) async {
    return http.get(
      '/api/cart/count',
      queryParameters: {"num_type": numType, "store_id": storeId},
    );
  }

  /// 获取购物车列表
  static Future getCartList(page, limit, {int status = 1, storeId}) async {
    return http.get(
      '/api/cart/list',
      queryParameters: {
        "page": page,
        "limit": limit,
        "status": status,
        "store_id": storeId,
      },
    );
  }

  /// 计算购物车价格
  static Future getCartCompute({ids = const []}) async {
    return http.post('/api/cart/compute', data: {"cartId": ids.join(',')});
  }

  ///删除购物车选项
  static Future delCart({ids = const []}) async {
    return http.post('/api/cart/del', data: {"ids": ids.join(',')});
  }

  /// 设置购物车数量
  static Future setCartNum({required id, required num, int type = 1}) async {
    return http.post(
      '/api/cart/num',
      data: {"id": id, "number": num, "type": type},
    );
  }

  /// 添加临时购物车
  static Future addCart({
    required productId,
    required cartNum,
    required deliveryType,
    required newAdd,
    required uniqueId,
    String? address,
    String? store_id,
    int? is_set,
    int? storeIntegralId,
    var seckillId,
    key,
  }) async {
    return http.post(
      '/api/cart/add',
      data: {
        "productId": productId,
        "cartNum": cartNum,
        "delivery_type": deliveryType,
        "new": newAdd,
        "uniqueId": uniqueId,
        "address": address ?? '',
        "store_id": store_id ?? '',
        "is_set": is_set,
        "storeIntegralId": storeIntegralId,
        "secKillId": seckillId,
        "key": key,
      },
    );
  }

  /// 重置购物车商品规格
  static Future resetCart({
    required int id,
    required productId,
    required int num,
    required String unique,
  }) {
    return http.post(
      "/api/v2/reset_cart",
      data: {"id": id, "product_id": productId, "num": num, "unique": unique},
    );
  }
}
