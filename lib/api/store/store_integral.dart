import 'package:live/utils/request.dart';

class StoreIntegralApi {
  static final HttpService http = HttpService();

  /// 获取积分商品列表
  static Future getIntegralList({
    required int page,
    required int limit,
    String? rangeIndex,
    String? classId
  }) async {
    return await http.get(
      '/api/store_integral/list',
      queryParameters: {'page': page, 'limit': limit, 'range': rangeIndex, 'class_id': classId},
    );
  }

  /// 获取积分商品详情

  static Future getGoodsDetail(int id) async {
    return await http.get('/api/store_integral/detail/$id');
  }


  static Future memberExpirationTimeAdjust({required String time, required int uid}) async {
    return await http.post('/api/store/user/memberExpirationTimeAdjust',data: {
      'time': time,
      'uid': uid,
    
    });
  }
  
}
