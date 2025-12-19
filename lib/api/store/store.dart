import 'package:live/utils/request.dart';

class StoreApi {
  static final HttpService http = HttpService();

  /// 门店数据
  static Future getStoreList() async {
    return await http.get('/api/store/user/storePhone');
  }
}
