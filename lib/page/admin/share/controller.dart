import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminShareController extends GetxController {
  final AdminShareState state = AdminShareState();
  @override
  void onInit() {
        getSpreadInfo();
    super.onInit();

  }
  Future<void> getSpreadInfo() async {

    var data = await UserApi.getPoster(0);
    //随机获取一张
    state.pic =  data; 

    update();
  }

    void saveToAlbum() async {
    //保存图片到相册
    try {
      EasyLoading.show(status: '保存中...');
      await saveNetworkImage(state.pic[state.index]);
      EasyLoading.showSuccess('保存成功');
    } catch (e) {
      EasyLoading.showError('保存失败');
    }
  }
}
class AdminShareState {
  var pic = [];
  var index = 0;


}