import 'package:dio/dio.dart';
import 'package:live/utils/request.dart';

class RechargeApi {
    static HttpService http = HttpService();

  static Future getList() async {
    return await http.get('/api/recharge/index');
  }

  static Future recharge({
    required int rechar_id,
    required String price,
    String? type = '0', // 0: 充值 1: 提现
    String? from = 'weixin'
  }) async {
    return await http.post('/api/recharge/recharge', data: {
      'rechar_id': rechar_id,
      'price': price,
      'type': type,
      'from': from, 
    },options: Options(
          headers: {
        "Form-type":"app"
      }
    ));

  }

  static Future pay({required String uni}) async {
    return await http.post('/api/recharge/pay', data: {
      'uni': uni,
      'pay_type': 'weixin',
      'from':'routine'
    },options: Options(
          headers: {
        "Form-type":"app"
      }
    ));
  }


  static Future isOrder(String orderId) async {
      return await http.get('/api/recharge/isOrder/$orderId');
  }
}