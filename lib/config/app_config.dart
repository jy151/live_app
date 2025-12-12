import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static late String title;
  static late String baseApi; //接口请求地址
  static late String appUrl; //接口请求地址

  static Future<void> initialization(String env) async {
    await dotenv.load(fileName: ".env", overrideWithFiles: [env]);
    AppConfig.title = dotenv.get("TITLE");
    AppConfig.baseApi = dotenv.get("BASE_API");
    AppConfig.appUrl = dotenv.get("APP_URL");
  }
}
