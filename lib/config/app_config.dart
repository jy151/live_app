import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppConfig {
  static late String title;
  static late String baseApi; //接口请求地址
  static late String appUrl; //接口请求地址
  static late String aliLiveMessageAppId; //阿里直播互动消息appId
  static late String aliLiveMessageAppKey; //阿里直播互动消息appKey
  static late String aliLiveMessageAppSign; //阿里直播互动消息appSign
  static late String appWs; //ws地址

  //连麦
  static late String aliLiveConnectAppName; //阿里直播连麦appName
  static late String aliLiveConnectAppId; //阿里直播连麦appId
  static late String aliLiveConnectAppKey; //阿里直播连麦appKey
  static late String aliLiveBeauty; //阿里直播美颜


  //微信
  static late String wxAppId;
  static late String wxAppSecret;

  static late String version;

  static Future<void> initialization(String env) async {
    await dotenv.load(fileName: ".env", overrideWithFiles: [env]);
    AppConfig.title = dotenv.get("TITLE");
    AppConfig.baseApi = dotenv.get("BASE_API");
    AppConfig.appUrl = dotenv.get("APP_URL");
    AppConfig.aliLiveMessageAppId = dotenv.get("ALI_LIVE_MESSAGE_APP_ID");
    AppConfig.aliLiveMessageAppKey = dotenv.get("ALI_LIVE_MESSAGE_APP_KEY");
    AppConfig.aliLiveMessageAppSign = dotenv.get("ALI_LIVE_MESSAGE_APP_SIGN");
    AppConfig.appWs = dotenv.get("APP_WS");
    AppConfig.aliLiveConnectAppName = dotenv.get("ALI_LIVE_CONNECT_APP_NAME");
    AppConfig.aliLiveConnectAppId = dotenv.get("ALI_LIVE_CONNECT_APP_ID");
    AppConfig.aliLiveConnectAppKey = dotenv.get("ALI_LIVE_CONNECT_APP_KEY");
    AppConfig.aliLiveBeauty = dotenv.get("ALI_LIVE_BEAUTY");
    AppConfig.wxAppId = dotenv.get("WX_APPID");
    AppConfig.wxAppSecret = dotenv.get("WX_AppSecret");

    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    AppConfig.version = packageInfo.version;
  }
}
