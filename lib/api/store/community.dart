import 'package:live/utils/request.dart';

class CommunityApi {
  static HttpService http = HttpService();

  static Future getVideoConfig() async {
    return await http.get('/api/community/video_config');
  }

  static Future getVideoList() async {
    return await http.get('/api/community/video_list');
  }

  static Future getRandomQuestions() async {
    return await http.get('/api/task/questions/getRandomQuestions');
  }

  static Future rewarded({String type = 'live'}) async {
    return await http.get(
      '/api/community/video_rewarded',
      queryParameters: {'type': type},
    );
  }

  static Future submitAnswer() async {
    return await http.get('/api/task/questions/submitAnswer');
  }
}
