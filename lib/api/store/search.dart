import 'package:live/utils/request.dart';

class SearchApi {
  static final HttpService http = HttpService();

  static Future getHotKeyword() async {
    return http.get('/api/search/hot_keyword');
  }
}
