import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/common.dart';
import 'package:live/api/store/extract.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class WithdrawalController extends GetxController {
  late TextEditingController moneyController;
  UserService userService = Get.find<UserService>();
  final state = WithdrawalState();

  @override
  void onInit() {
    super.onInit();
    moneyController = TextEditingController();
  }

  //提现
  void withdraw() async {
    try {
      EasyLoading.show(status: '提现中...');
      await ExtractApi.cash( 
        money: moneyController.text,
        extractType: 'weixin',
        channelType: '',
        qr_url:state.image,
      );
      EasyLoading.dismiss();
      await Get.toNamed(
        AppRouters.common_success,
        arguments: {"title": "提现成功", "label": "提现成功,请等待管理员审核"},
      );
      await userService.syncUserInfo();
      update();
    } catch (e) {
      showError(e, "提现失败");
    }
  }

  void uploadImage() async { 
    var image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      var data = await CommonApi.uploadImage('pics', image.path);
      if (data != null) {
        state.image = data['url'];
      }
    }
    update();
  }

  void deleteImage() {
    state.image = '';
    update();
  }
}

class WithdrawalState {
  var image = '';
}
