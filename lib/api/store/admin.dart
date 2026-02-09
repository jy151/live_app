import 'dart:convert';
import 'package:live/utils/request.dart';


class AdminApi {
  static final HttpService http = HttpService();
  static Future setShowIntegral({int? id, int? is_show}) async {
    return await http.post(
      '/api/store/product/set_show_integral',
      data: {'id': id, 'is_show': is_show},
    );
  }

  static Future getIntegralAttr({int? id}) async {
    return await http.get('/api/store/product/get_integral_attr/${id}');
  }

  static Future getUserList({
    int? page,
    int? limit,
    String? nickname,
    int? group_id,
    int? level,
    int? label_id,
  }) async {
    return await http.get(
      '/api/store/user/list',
      queryParameters: {
        "page": page,
        "limit": limit,
        "nickname": nickname,
        "group_id": group_id,

        "level": level,
        "label_id": label_id,
      },
    );
  } 

  static Future<void> setIntegralAttr(var id,var list,var type,var integral_id) async {
    print(jsonEncode({
      'type': type,
      'integral_id': integral_id,
      'attr_value': list}));
    return await http.post('/api/store/product/update_integral_attrs/${id}', data: {
      'type': type,
      'integral_id': integral_id,
      
      'attr_value': list});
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
      '/api/store/order/list',
      queryParameters: {
        'page': page,
        'limit': limit,
        'status': status,
        'type': type,
        'search': search,
      },
    );
  }

  static Future getOrderDetail(String id) async {
    return await http.get('/api/store/order/detail/${id}');
  }
}
