import 'package:live/utils/request.dart';

class ReplyApi {
  static final HttpService http = HttpService();

  /// 获取商品评价列表
  static Future getReplyList(
    page,
    limit, {
    required int goodsId,
    int? type,
  }) async {
    return http.get(
      '/api/reply/list/$goodsId',
      queryParameters: {'page': page, 'limit': limit, 'type': type},
    );
  }

  /// 获取商品评价列表
  static Future getReplyConfig({required int goodsId}) async {
    return http.get('/api/reply/config/$goodsId');
  }
}
