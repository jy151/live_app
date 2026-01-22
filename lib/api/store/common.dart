import 'package:dio/dio.dart';
import 'package:live/utils/request.dart';

class CommonApi {
  static HttpService http = HttpService();

  static Future getHomeData() async {
    return await http.get('/api/index');
  }

  static Future getIndexData() async {
    return await http.get('/api/getIndexData');
  }

  static Future getCarouselList({String type = '1'}) async {
    return await http.get('/api/carouselList/${type}');
  }

  ///上传
  static Future uploadImage(var filename, var pics) async {
    return await http.post(
      '/api/upload/image',
      data: FormData.fromMap({
        'pics': await MultipartFile.fromFile(pics),
        'filename': filename,
      }),

      options: Options(
        headers: {'Content-Type': 'multipart/form-data', 'filename': filename},
      ),
    );
  }

  static Future getMultiplePhone() async {
    return await http.get('/api/site_config_multiple_phone');
  }

  static Future feedback(String rela_name, String phone, String content) async {
    return await http.post(
      '/api/user/service/feedback',
      data: {"rela_name": rela_name, "phone": phone, "content": content},
    );
  }

  static Future versionApp() async{
      return await http.get(
      '/api/versionApp'
    );
  }
}
