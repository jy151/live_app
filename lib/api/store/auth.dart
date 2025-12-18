import 'package:live/utils/request.dart';

class StoreAuthApi {
  static HttpService http = HttpService();

  ///注册
  static Future register(
    String account,
    String password,
    String captcha,
    String spread,
  ) async {
    return await http.post(
      '/api/register',
      data: {
        "account": account,
        "captcha": captcha,
        "password": password,
        "spread": spread,
      },
    );
  }

  /// 发送验证码
  static Future verify(String phone, String type, String key) async {
    return await http.post(
      '/api/register/verify',
      data: {"phone": phone, "type": type, "key": key},
    );
  }

  static Future verifyCode() async {
    return await http.get('/api/verify_code');
  }
}
