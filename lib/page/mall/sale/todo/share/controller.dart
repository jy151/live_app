import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class TodoShareController extends GetxController {
  final TodoShareState state = TodoShareState();

  @override
  void onInit() async {
    super.onInit();
    await getSpreadInfo();
  }

  Future<void> getSpreadInfo() async {
    var data = await UserApi.getSpreadInfo();
    //随机获取一张
    var pics = data['spread'] ?? []
      ..shuffle();
    if (pics.isNotEmpty) {
      state.pic = pics.first['pic'];
    }

    update();
  }

  void saveToAlbum() async {
    //保存图片到相册
    try {
      EasyLoading.show(status: '保存中...');
      await saveNetworkImage(state.pic);
      EasyLoading.showSuccess('保存成功');
    } catch (e) {
      EasyLoading.showError('保存失败');
    }
  }
}

class TodoShareState {
  var pic = "";
}
