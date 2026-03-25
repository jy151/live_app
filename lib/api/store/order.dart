import 'package:dio/dio.dart';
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
    return http.post('/api/order/pay', data: data,options: Options(
      headers: {
        "Form-type":"app"
      }
    ));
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
  static Future getOrderDetail(var orderId) async {
    return http.get('/api/order/detail/$orderId');
  }

  ///退款列表
  static Future getOrderRefundCartInfo(int id) {
    return http.get("/api/order/refund/cart_info/$id");
  }

  /// 获取退款详情
  static Future getRefundCartInfoDetail(var data) {
    return http.post("/api/order/refund/cart_info", data: data);
  }

  /// 申请退款
  /// id: 订单ID
  /// text: 退款原因
  /// refund_reason_wap_explain: 退款原因说明
  /// refund_reason_wap_img: 退款图片
  /// refund_type: 退款类型
  /// uni: 用户ID
  /// cart_ids: 购物车ID列表
  /// refund_price: 退款金额
  static Future applyRefund({
    required int id,
    required String text,
    required String refund_reason_wap_explain,
    required String refund_reason_wap_img,
    required int refund_type,
    required uni,
    required var cart_ids,
    required double refund_price,
  }) {
    return http.post(
      "/api/order/refund/apply/$id",
      data: {
        "cart_ids": cart_ids,
        "refund_reason_wap_explain": refund_reason_wap_explain,
        "refund_reason_wap_img": refund_reason_wap_img,
        "refund_type": refund_type,

        "text": text,
        "refund_price": refund_price,
        "uni": uni,
      },
    );
  }

  /// 获取退款原因
  static Future getRefundReason() async {
    return http.get("/api/order/refund/reason");
  }

  /// 获取退款列表
  static Future geRefundList({
    required page,
    required limit,
    type = -3,
    refund_type,
    required search,
  }) {
    return http.get(
      "/api/order/refund/list",
      queryParameters: {
        "type": type,
        "page": page,
        "limit": limit,
        "refund_type": refund_type,
        "search": search,
      },
    );
  }

  /// 获取退款详情
  static Future getRefundDetail(String id) async {
    return http.get("/api/order/refund/detail/$id");
  }

  /// 撤销退款
  static Future cancelRefund(String id) async {
    return http.post("/api/order/refund/cancel/$id");
  }

  /// 获取订单商品
  static Future getOrderProduct(String unique) async {
    return http.post("/api/order/product", queryParameters: {'unique': unique});
  }

  /// 获取订单商品
  static Future getOrderExpress(String orderId) async {
    return http.get("/api/order/express/$orderId");
  }

  static Future<dynamic> submitEvaluate(
    String unique,
    int product_score,
    int service_score,
    int delivery_score,
    String comment,
    int reply_scorereply_score,
    List pics,
  ) async {
    return http.post(
      '/api/order/comment',
      data: {
        'unique': unique,
        'product_score': product_score,
        'service_score': service_score,
        'delivery_score': delivery_score,
        'reply_score': reply_scorereply_score,
        'comment': comment,
        'pics': pics,
        'is_sync': 0,
      },
    );
  }

  /// 物流
  static Future submitExpress({
    required String refund_express,
    required String refund_explain,
    required int id,
    String refund_express_name = '',
    String refund_img = '',
  }) async {
    return http.post(
      "/api/order/refund/express",
      data: {
        "refund_express": refund_express,
        "refund_explain": refund_explain,
        "id": id,
        "refund_express_name": refund_express_name,
        "refund_img": refund_img,
      },
    );
  }


  /// 确认收货
  /// 
  static Future orderTake(String orderId) async {
    return http.post("/api/order/take",data: {'uni': orderId});
  }
}
