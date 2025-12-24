import 'package:live/utils/request.dart';

class AddressApi {
  static HttpService http = HttpService();

  /// 获取地址列表
  static Future getAddressList(page, limit) async {
    return await http.get(
      '/api/address/list',
      queryParameters: {'page': page, 'limit': limit},
    );
  }

  ///获取城市数据
  static Future getCityData() async {
    return await http.get('/api/city_list');
  }

  /// 保存地址
  /// 保存地址
  /// [params] 参数结构如下:
  /// {
  ///   "real_name": "宋",
  ///   "phone": "17379951093",
  ///   "detail": "111222333",
  ///   "id": "1",
  ///   "address": {
  ///     "province": "天津市",
  ///     "city": "市辖区",
  ///     "district": "和平区",
  ///     "street": "劝业场街道",
  ///     "city_id": 371
  ///   },
  ///   "is_default": 0,
  ///   "longitude": "",
  ///   "latitude": ""
  /// }
  static Future saveAddress(Map<String, dynamic> params) async {
    return await http.post('/api/address/edit', data: params);
  }

  /// 删除地址
  static Future deleteAddress(int id) async {
    return await http.post('/api/address/del', data: {'id': id});
  }

  /// 获取地址详情
  static Future getAddressDetail(int id) async {
    return await http.get('/api/address/detail/$id');
  }

  /// 获取默认地址
  static Future getAddressDefault() async {
    return await http.get('/api/address/default');
  }

  /// 设置默认地址
  static Future setAddressDefault(int id) async {
    return await http.post('/api/address/default/set', data: {'id': id});
  }
}
