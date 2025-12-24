import 'package:live/utils/request.dart';

class ReplyApi {
  static final HttpService http = HttpService();

  /// 获取商品评价列表
  static Future getReplyList(page, limit, {required int goodsId}) async {
    return http.get(
      '/api/reply/list/$goodsId',
      queryParameters: {'page': page, 'limit': limit},
    );
  }
}
