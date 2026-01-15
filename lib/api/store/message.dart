import 'package:live/utils/request.dart';

class MessageApi {
  static HttpService http = HttpService();

  static Future getMessageList({int page = 1, int limit = 10}) async {
    return await http.get(
      '/api/user/message',
      queryParameters: {'page': page, 'limit': limit},
    );
  }
}
