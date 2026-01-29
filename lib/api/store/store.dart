import 'package:live/utils/request.dart';

class StoreApi {
  static final HttpService http = HttpService();

  /// 门店数据
  static Future getStorePhone() async {
    return await http.get('/api/user/storePhone');
  }

  /// 获取门店详情
  static Future getStoreDetail({
    required int storeId,
    double? latitude,
    double? longitude,
  }) async {
    return await http.get(
      '/api/nearby_store',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'store_id': storeId,
      },
    );
  }

  /// 获取门店首页信息
  static Future getStaging({is_manager = 1}) async {
    return await http.get('/api/store/staff/staging?is_manager=$is_manager');
  }

  static Future getStaffInfo() async {
    return await http.get('/api/store/staff/info');
  } 

  /// 管理商品列表
  static Future getAdminGoodsList({
    int page = 1,
    int limit = 20,
    String? storeName,
    int? type,
  }) async {
    return await http.get('/api/store/product/integral_list', queryParameters: {
      'page': page,
      'limit': limit,

    });
  }



  /// 扫码核销获取订单信息
  static Future getStoreVerifyPoint({required  type,required  verify_code,required  code_type}) async {
    return await http.get('/api/store/order/writeoff_info/${type}', queryParameters: {
      'verify_code': verify_code,
      'code_type': code_type,
    });
  }
 

  /// 核销
  static Future writeoff({required int type,required  oid}) async {
    return await http.post('/api/store/order/writeoff', queryParameters: {
      'oid': oid,

    });
  }
}
