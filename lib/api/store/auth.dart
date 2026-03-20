import 'package:live/utils/request.dart';

class StoreAuthApi {
  static HttpService http = HttpService();

  ///注册
  static Future register(
    String account,
    String password,
    String captcha,
    String? spread,
  ) async {
    return await http.post(
      '/api/register',
      data: {
        "account": account,
        "captcha": captcha,
        "password": password,
        "spread_spid": spread,
      },
    );
  } 

  /// 发送验证码
  static Future verify(String phone, String type, String? key) async {
    return await http.post(
      '/api/register/verify',
      data: {
        "phone": phone,
        "type": type,
        "key": key,
        "captchaType": "clickWord",
        "captchaVerification": "",
      },
    );
  }

  /// 获取验证码 Code
  static Future verifyCode() async {
    return await http.get('/api/verify_code');
  }

  /// 手机号+ 验证码登录
  static Future loginMobile(String phone, String captcha) async {
    return await http.post(
      '/api/login/mobile',
      data: {"phone": phone, "captcha": captcha},
    );
  }

  /// 密码登录
  static Future loginPassword(String phone, String password) async {
    return await http.post(
      '/api/login',
      data: {"account": phone, "password": password}, 
    );
  }

  static Future<void> bindPhone(String phone, String code) async {
    return await http.post(
      '/api/user/binding',
      data: {"phone": phone, "captcha": code},
    );
  }

  /// 微信 APP 登录
  static Future<void> getWechatOpenId(String code,  String login_type) async {
    return await http.get(
      '/api/user/getWechatOpenId',
      queryParameters: {"code": code,  "login_type": "app"},
    );
  }

  static Future<void> registerReset(
    String account,
    String captcha,
    String password,
  ) async {
    return await http.post(
      '/api/register/reset',
      data: {"account": account, "captcha": captcha, "password": password},
    );
  }

  /// 注销
  static Future<void> cancelAccount(String phone, String code) async {
    return await http.post(
      '/api/cancel/user',
      data: {"account": phone, "captcha": code},
    );
  }

  ///微信 APP 登录
  static Future<void> wxLogin(var userinfo,var phone) async {
    return await http.post(
      '/api/wechat/app_auth',
      data: {"userinfo": userinfo, "phone": phone},
    );
  }
}
