import 'package:live/utils/request.dart';

class SignApi {
  static HttpService http = HttpService();

  static Future getCalendar(String month) async {
    return await http.get('/api/sign/calendar?time=$month');
  }

  static Future getRecord(int page, int limit) async {
    return await http.get('/api/sign/list?page=$page&limit=$limit');
  }

  static Future signIn() async {
    return await http.post('/api/sign/integral');
  }
}
