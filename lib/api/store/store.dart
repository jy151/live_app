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
}
