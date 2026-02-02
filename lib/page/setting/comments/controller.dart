import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/common.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CommentsController extends GetxController {
  final CommentsState state = CommentsState();
  String? title;
  @override
  void onInit() {
    title = Get.arguments;
    super.onInit();
  }

  void feedback() async {
    try {
      var userService = Get.find<UserService>();
      var rela_name = userService.user.value.realName == null
          ? userService.user.value.realName
          : userService.user.value.nickname;
      var phone = userService.user.value.phone ?? '';
      EasyLoading.show(status: '反馈中...');
      var res = await CommonApi.feedback(
        rela_name ?? "保密",
        phone,
        state.content ?? '',
      );
      EasyLoading.dismiss();
      Get.back();
      await Get.toNamed(
        AppRouters.common_success,
        arguments: {'title': '反馈成功', 'label': '感谢您对望驼平台提出意见，我们会加以改正，做的更好～'},
      );
    } catch (e) {
      showError(e, '反馈失败');
    }
  }
}

class CommentsState {
  String? content;
  bool? isAnonymous;
}
