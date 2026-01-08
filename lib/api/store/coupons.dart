import 'package:live/utils/request.dart';

class CouponsApi {
  static HttpService http = HttpService();

  static Future getCoupons(int page, int limit, {int? type}) async {
    return await http.get(
      '/api/coupons',
      queryParameters: {
        'page': page,
        'limit': limit,
        'type': type == -1 ? null : type,
      },
    );
  }

  /// 领取优惠券
  /// [couponId] 优惠券ID
  static Future receiveCoupons(int couponId) async {
    return await http.post('/api/coupon/receive', data: {'couponId': couponId});
  }

  /// 获取订单优惠券
  static Future getOrderCoupons(
    String price,
    Map<String, dynamic> param,
  ) async {
    return await http.get('/api/coupons/order/$price', queryParameters: param);
  }

  /// 获取订单优惠券
  static Future getUserCoupons(int page, int limit, {int type = 0}) async {
    return await http.get(
      '/api/coupons/user/$type',
      queryParameters: {'page': page, 'limit': limit},
    );
  }

  /// 获取订单优惠券
  static Future getUserCouponsNum() async {
    return await http.get('/api/coupons/user/num');
  }

  /// 获取优惠券列表
  static Future getCouponsList(
    int page,
    int limit, {
    int? type,
    int? defaultOrder,
    int? timerOrder,
    int? priceOrder,
  }) async {
    return await http.get(
      '/api/v2/coupons',
      queryParameters: {
        'page': page,
        'limit': limit,
        'type': type,
        'defaultOrder': defaultOrder,
        'timerOrder': timerOrder,
        'priceOrder': priceOrder,
      },
    );
  }
}
