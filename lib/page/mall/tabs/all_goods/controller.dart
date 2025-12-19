import 'package:get/get.dart';
import 'package:live/api/store/goods.dart';

class AllGoodsController extends GetxController {
  AllGoodsState state = AllGoodsState();
  @override
  void onInit() async {
    await getGoodsCategory();
    super.onInit();
  }

  /// 获取分类
  Future<void> getGoodsCategory() async {
    var data = await GoodsApi.getGoodsCategory();
    state.goodsCategory = data ?? [];
    if (state.goodsCategory.isNotEmpty) {
      var first = state.goodsCategory[0];
      state.currentCategoryId = first['id'];
      var children = first['children'];
      if (children.isNotEmpty) {
        state.currentSubCategoryId = children[0]['id'];
        state.subCategoryList = children ?? [];
      }
    }
    update();
  }

  /// 切换一级分类
  void changeCategory(int index) {
    state.currentCategoryId = state.goodsCategory[index]['id'];
    var children = state.goodsCategory[index]['children'];
    if (children.isNotEmpty) {
      state.currentSubCategoryId = children[0]['id'];
      state.subCategoryList = children ?? [];
    }

    update();
  }

  /// 切换二级分类
  void changeSubCategory(int index) {
    state.currentSubCategoryId = state.subCategoryList[index]['id'];
    update();
  }
}

class AllGoodsState {
  var goodsCategory = [];
  //当前一级分类 Id
  var currentCategoryId = 0;

  //当前二级分类 Id
  var currentSubCategoryId = 0;

  //二级分类列表
  var subCategoryList = [];
}
