import 'package:live/utils/request.dart';

class ExtractApi {
  static HttpService http = HttpService();

  static Future cash({
    required String money,
    String extractType = 'balance',
    String channelType = '',
    String qr_url = '',
  }) async {
    return await http.post(
      '/api/extract/cash',
      data: {
        "money": money,
        "extract_type": extractType,
        "channel_type": channelType,
        "qrcode_url": qr_url,
      },
    );
  }
}
