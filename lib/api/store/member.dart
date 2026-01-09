import 'package:live/utils/request.dart';

class MemberApi {
  static final HttpService http = HttpService();

  /// 获取会员信息
  static Future getMemberInfo() async {
    return await http.get('/api/user/level/info');
  }
}
