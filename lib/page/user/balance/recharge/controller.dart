import 'package:get/get.dart';
import 'package:live/api/store/recharge.dart';

class RechargeController extends GetxController{
  final state = RechargeState();
 @override
  void onInit() async {
    await getList();
    super.onInit();
  }


  Future<void> getList() async{ 
    var res = await RechargeApi.getList();
    state.list = res['recharge_quota'];
    state.recharge_attention = res['recharge_attention'] ?? [];
    state.user_now_money = res['user_now_money'];
    state.selectedIndex = 0;
    update();
   
  }
}

class RechargeState {
  var list = [];
  var selectedIndex = 0;
  var recharge_attention = [];
  var user_now_money = "0.00";
}