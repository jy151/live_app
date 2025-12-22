import 'package:live/utils/request.dart';

class CartApi {
  static final HttpService http = HttpService();

  /// 设置购物车数量
  /// @param product_id 商品ID
  /// @param num 数量
  /// @param unique 唯一标识
  /// @param type 类型 1: 购物车 2: 立即购买
  /// @return
  static Future setCartNum({
    required int productId,
    required int num,
    required String unique,
    int type = 1,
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
  static Future getCartCount({int numType = 0}) async {
    return http.get('/api/cart/count', queryParameters: {"num_type": numType});
  }

  /// 获取购物车列表
  static Future getCartList({int status = 1}) async {
    return http.get('/api/cart/list', queryParameters: {"status": status});
  }
}
