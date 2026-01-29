import 'package:live/utils/request.dart';

class UserApi {
  static final HttpService http = HttpService();

  static Future getCurrentUser() async {
    return await http.get("/api/userinfo");
  }

  static Future getUserInfo() async {
    return await http.get("/api/diy/user_info");
  }

  /// 获取当前用户详细信息
  static Future getUser() async {
    return await http.get("/api/user");
  }

  ///  编辑用户信息
  static Future editUser({
    String? nickname,
    String? avatar,
    List extendInfo = const [],
  }) async {
    return await http.post(
      "/api/user/edit",
      data: {"nickname": nickname, "avatar": avatar, "extend_info": extendInfo},
    );
  }

  /// 获取协议
  static Future getProtocol(String type) async {
    return await http.get("/api/user_agreement/$type");
  }

  /// 获取协议
  static Future getSpreadInfo() async {
    return await http.get("/api/user/spread_info");
  }

  /// 获取充值消费记录
  static Future getMoneyList({
    int type = 0,
    int page = 1,
    int limit = 10,
  }) async {
    return await http.get(
      "/api/v2/user/money_list/$type",
      queryParameters: {"page": page, "limit": limit},
    );
  }

  /// 获取积分规则
  static Future getPointsRule() async {
    return await http.get("/api/user_agreement/points_rule");
  }
  
  /// 获取海报
  static Future getPoster(type) async {
    return await http.get("/api/user/generate/$type");
  }

  /// 获取答题列表
  static Future getUserTask() async {
    return await http.get("/api/user/getUserTask");
  }
  /// 获取红包列表
  static Future getRedBagList({
    int page = 1,
    int limit = 10, 
  }) async {
    return await http.get("/api/getRedEnvelopesList", queryParameters: {"page": page, "limit": limit});
  }


  ///获取聊天记录
  static Future getServiceRecord({
    int page = 1,
    int limit = 10,
    int uidTo = 0,
    int toUid = 0,
  }) async {
    return await http.get("/api/v2/user/service/record", queryParameters: {"page": page, "limit": limit, "uidTo": uidTo,'toUid':toUid});
  }


  /// 新人专享规则
  static Future getNewUserRule() async {
    return await http.get("/api/user_agreement/newcomer_agreement");
  }


  /// 新人专享商品
  static Future getNewUserProductList(page,limit) async {
    return await http.get("/api/marketing/newcomer/product_list", queryParameters: {"page": page, "limit": limit});
  }
  static Future getNewUserGiftList() async {
    return await http.get("/api/marketing/newcomer/gift");
  }
}
