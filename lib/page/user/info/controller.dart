import 'package:get/get.dart';
import 'package:fluwx/fluwx.dart';
import 'package:live/api/store/auth.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/common.dart';
import 'package:live/service/app_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class SettingInfoController extends GetxController {
  final String cancel_account = "/cancel_account";
  final UserService userService = Get.find();
  final state = SettingInfoState();
  AppService appService = Get.find();
  var _wxListen;



  @override
  void onInit() {
    state.avatar = userService.user.value.avatar ?? '';
    state.phone = userService.user.value.phone ?? '';
    state.nickname = userService.user.value.nickname ?? '';


      _wxListen = (response) async {
      print(response);
      if (response is WeChatAuthResponse) {
        var errStr = response.errStr;
        var errCode = response.errCode;
        if (errCode == 0) {
          var data = await StoreAuthApi.getWechatOpenId(response.code ?? '', 'app');
          print('微信授权成功');




        }
      }
    };
    appService.fluwx.addSubscriber(_wxListen);
    update();
    super.onInit();
  }

  void save() async {
    try {
      EasyLoading.show(status: '保存中...');
      await UserApi.editUser(
        nickname: state.nickname,
        avatar: state.avatar,
        extendInfo: [],
      );
      await userService.syncUserInfo();
      EasyLoading.dismiss();
      Get.back();
    } catch (e) {
      showError(e, '保存失败');
    }
  }

  void pickAvatarFromCamera() async {
    /// 是否有相册权限
    try{
      state.isPermissionIng = true;
      update();
      Get.back();
      Get.snackbar('获取相机权限', '因为需要上传头像，请授权相机权限');
      var image = await ImagePicker().pickImage(source: ImageSource.camera);
      if (image != null) {
        var data = await CommonApi.uploadImage('pics', image.path);
        if (data != null) {
          state.avatar = data['url'];
        }
      }
      update();

    }finally{
      state.isPermissionIng = false;
    }


  }

  void pickAvatarFromGallery() async {
    try{
      state.isPermissionIng = true;
      update();
      Get.back();
      Get.snackbar('获取相册权限', '因为需要上传头像，请授权相册权限');
      var image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image != null) {
        var data = await CommonApi.uploadImage('pics', image.path);
        if (data != null) {
          state.avatar = data['url'];
        }
      }
      update();

    }finally{
      state.isPermissionIng = false;
    }

  }

  void wxAuth() async {
    await appService.fluwx.authBy(which: NormalAuth(scope: 'snsapi_userinfo', state: 'wechat_sdk_demo_test'));
  }

  @override
  void dispose() {
    appService.fluwx.removeSubscriber(_wxListen);

    super.dispose();
  }
}

class SettingInfoState {
  String avatar = '';
  String phone = '';
  String nickname = '';

  bool isPermissionIng = false;
}
