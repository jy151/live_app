import 'package:live/utils/request.dart';

class LiveApi {
  static HttpService http = HttpService();

  static Future getLiveConfig() async {
    return await http.get('/api/live_config');
  }

  static Future getLiveList(
    int page,
    int limit, {
    int? live_status,
    int? class_id,
    String? keyword,
  }) async {
    return await http.get(
      '/api/live/list',
      queryParameters: {
        'keyword': keyword,
        'page': page,
        'limit': limit,
        'live_status': live_status,
        'class': class_id,
      },
    );
  }

  ///获取直播分类列表
  static Future getLiveClassList() async {
    return await http.get('/api/live/classList');
  }

  /// 获取直播间详情
  static Future getLiveRoomDetail(int id) async {
    return await http.get('/api/live/liveRoomDetail/$id');
  }

  /// 获取关注列表
  static Future getMyFollowsList({
    int page = 1,
    int limit = 20,
    int status = 0,
  }) async {
    return await http.get(
      '/api/live/myFollowsList',
      queryParameters: {'page': page, 'limit': limit, 'status': status},
    );
  }

  /// 关注主播
  static Future followTheAnchor({int id = 1, int status = 0}) async {
    return await http.post(
      '/api/live/followTheAnchor',
      data: {'id': id, 'status': status},
    );
  }

  /// 获取礼物列表
  static Future getLiveGiftList() async {
    return await http.get('/api/live/getLiveGift');
  }

  ///获取直播间商品
  static Future getLiveGoodsList({
    int page = 1,
    int limit = 20,
    String keyword = "",
    required int liveId,
  }) async {
    return await http.get(
      '/api/live/liveRoomGoods/${liveId}',
      queryParameters: {'page': page, 'limit': limit, 'keyword': keyword},
    );
  }

  /// 获取直播 token
  static Future getLiveToken(int uid) async {
    return await http.get('/api/live/create_base64_token/$uid');
  }

  /// 获取用户信息
  static Future getUserInfos(var uids) async {
    return await http.get(
      '/api/user/liveUidName',
      queryParameters: {'ids': uids},
    );
  }

  /// 获取直播场次列表
  static Future getLiveAnchorList({
    int page = 1,
    int limit = 20,
    int? live_status = 100,
    int? class_id = 100,
  }) async {
    return await http.get(
      '/api/live/listAnchor',
      queryParameters: {
        'live_status': live_status,
        'page': page,
        'limit': limit,
        'class': class_id,
      },
    );
  }

  static Future getLuckyBagInfo(id) async {
    return await http.get(
      '/api/live/grabDetail',
      queryParameters: {'fudai_id': id},
    );
  }

  static Future luckyBagGrab(id) async {
    return await http.post('/api/live/grab', data: {'fudai_id': id});
  }

  static Future grabRedEnvelopes(id) async {
    return await http.post('/api/live/grabRedEnvelopes', data: {'red_id': id});
  }

  static Future startRecording(userId, liveId,channelid) async {
    return await http.post(
      '/api/live/startRecording',
      data: {'userId': userId, 'liveId': liveId, 'channelid': channelid},
    );
  }

  static Future getLuckyBagList({
    int page = 1,
    int limit = 20,
  }) async {
    return await http.get(
      '/api/integral/lucky_bag',
      queryParameters: {'page': page, 'limit': limit},
    );
  }

  static Future getRedEnvelopesDetail(id) async {
    return await http.get('/api/live/redEnvelopesDetail', queryParameters: {'red_id': id});
  }


  static Future stopRecording(int liveId) async {
    return await http.post('/api/live/stopRecording', data: {'liveId': liveId});
  }


  static Future getUserLive(int liveId,String keyword,int NextTimestamp) async {
    return await http.get(
      '/api/live/getUserLive/$liveId',
      queryParameters: {'keyword': keyword, 'nextTimestamp': NextTimestamp},
    );
  }

  /// 修改主播录制
  static Future<void> updateRecording(int? liveId, List<dynamic> remoteUserList) async {
    return await http.post(
      '/api/live/updateRecording',
      data: {
        'liveId': liveId,
        'userId': remoteUserList,
      },
    );
  }

  static Future muteUser(var uid, var is_mute, var liveId) async {
    return await http.get(
      '/api/live/isMute/$uid/$is_mute/$liveId',
    );
  }
}
