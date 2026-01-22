import 'package:live/utils/request.dart';

class MemberApi {
  static final HttpService http = HttpService();

  /// 获取会员信息
  static Future getMemberInfo() async {
    return await http.get('/api/user/level/info');
  }
  /// 获取会员信息
  static Future getUserLevelList() async {
    return await http.get('/api/store/user/getUserLevelList');
  }

  static Future updateUserLevel(var uid, var levelId) async {
    return await http.post('/api/store/user/memberLevelAdjust', data: {
      'uid': uid,
      'level_id': levelId,
    });
  }

  static Future<void> updateUserIntegral(var uid, var i) async {
    return await http.post('/api/store/user/giftUserPoints', data: {
      'uid': uid,
      'points': i,
    });
  }

  static Future deleteUser(var uid) async {
    return await http.post('/api/store/user/memberUnbind', data: {
      'uid': uid,
    });
  }
}
