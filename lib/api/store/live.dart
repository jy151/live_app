import 'package:live/utils/request.dart';

class LiveApi {
  static HttpService http = HttpService();

  // static Future getLiveConfig() async {
  //   return await http.get('/api/live_config');
  // }

  static Future getLiveList(int page, int limit, {int? live_status}) async {
    return await http.get(
      '/api/live/list',
      queryParameters: {
        'page': page,
        'limit': limit,
        'live_status': live_status,
      },
    );
  }

  static Future getLiveClassList() async {
    return await http.get('/api/live/classList');
  }

  static Future getLiveRoomDetail(int id) async {
    return await http.get('/api/live/liveRoomDetail/$id');
  }
}
