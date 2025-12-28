import 'package:live/utils/request.dart';

class OrderApi {
  static HttpService http = HttpService();

  /// 获取订单信息
  static Future checkShipping(String cartId, int newType) async {
    return http.post(
      '/api/order/check_shipping',
      data: {'cartId': cartId, 'new': newType},
    );
  }

  /// 确认订单
  /// cartId: 购物车ID
  /// newType: 是否新订单
  /// addressId: 地址ID
  /// shippingType: 配送方式 1:快递 2:自提
  /// storeId: 店铺ID
  /// couponId: 优惠券ID
  /// luckRecordId: 抽奖记录ID
  static Future orderConfirm({
    required String cartId,
    int newType = 1,
    int addressId = 0,
    int shippingType = 1,
    int storeId = 0,
    String couponId = '0',
    String luckRecordId = '',
  }) async {
    return http.post(
      '/api/order/confirm',
      data: {
        "cartId": cartId,
        "new": newType,
        "addressId": addressId,
        "shipping_type": shippingType,
        "store_id": storeId,
        "couponId": couponId,
        "luckRecordId": luckRecordId,
      },
    );
  }

  static Future createOrder(String key, Map<String, dynamic> data) async {
    return http.post('/api/order/create/$key', data: data);
  }

  /// 收银台订单
  static Future cashierOrder(String key) async {
    return http.get('/api/order/cashier/$key/order');
  }

  //计算订单价格
  static Future computedOrder(String key, Map<String, dynamic> data) async {
    return http.post('/api/order/computed/$key', data: data);
  }

  /// 支付订单
  static Future payOrder(Map<String, String> data) {
    return http.post('/api/order/pay', data: data);
  }

  /// 订单列表
  static Future orderList(
    int page,
    int limit, {
    int? status,
    int? type,
    String? search,
  }) {
    return http.get(
      '/api/order/list',
      queryParameters: {
        'page': page,
        'limit': limit,
        'status': status,
        'type': type,
        'search': search,
      },
    );
  }

  /// 获取订单信息
  static Future getOrderDetail(int orderId) async {
    return http.get('/api/order/detail/$orderId');
  }

  ///退款列表
  static Future getOrderRefundCartInfo(int id) {
    return http.get("/api/order/refund/cart_info/$id");
  }
}
