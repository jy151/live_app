import 'dart:convert';
import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePreviewController extends GetxController {
  final LivePreviewState state = LivePreviewState();
  WebViewEnvironment? webViewEnvironment;

  var userService = Get.find<UserService>();

  @override
  void onInit() async {
    await getLiveToken();
    super.onInit();
  }

  Future<void> getLiveToken() async {
    var token = await LiveApi.getLiveToken(userService.user.value.uid!);
    //将 json 装换成 url参数
    token['userId'] = userService.user.value.uid!;
    var url = Uri.encodeComponent(json.encode(token));

    state.params = url;
    update();
  }
}

class LivePreviewState {
  String params = '';
}
