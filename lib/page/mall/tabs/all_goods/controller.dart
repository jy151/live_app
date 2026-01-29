import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/widgets.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/mall/goods/sku/view.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/tabs/all_goods/cart/view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/mall/tabs/all_goods/cart/controller.dart';

class AllGoodsController extends GetxController {
  AllGoodsState state = AllGoodsState();
  final Logger _logger = Logger();
  final UserService userService = Get.find<UserService>();
  @override
  void onInit() async {
    super.onInit();
  }

  void init() async {
    await getGoodsCategory();
    await getCartCount();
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
        var thirdCategoryList = children[0]['children'] ?? [];
        //拷贝
        _initThirdCategoryList(thirdCategoryList);
      }
      await getGoodsList();
    }
    update();
  }

  /// 切换一级分类
  void changeCategory(int index) {
    state.currentCategoryId = state.goodsCategory[index]['id'];
    var children = state.goodsCategory[index]['children'];
    state.currentSubCategoryId = 0;
    state.thirdCategorySelectedId = 0;
    if (children.isNotEmpty) {
      state.currentSubCategoryId = children[0]['id'];
      _initSubCategoryList(children);

      var thirdCategoryList = children[0]['children'] ?? [];
      //拷贝
      _initThirdCategoryList(thirdCategoryList);
    }
    getGoodsList();

    update();
  }

  /// 切换二级分类
  void changeSubCategory(int index) {
    state.currentSubCategoryId = state.subCategoryList[index]['id'];
    var thirdCategoryList = state.subCategoryList[index]['children'] ?? [];
    //拷贝
    _initThirdCategoryList(thirdCategoryList);
    getGoodsList();
    update();
  }

  /// 切换三级分类
  void changeThirdCategory(int index) {
    state.thirdCategorySelectedId = state.thirdCategoryList[index]['id'];
    getGoodsList();
    update();
  }

  /// 初始化三级分类列表
  void _initThirdCategoryList(thirdCategoryList) {
    state.thirdCategoryList = thirdCategoryList.map((e) => e).toList();
    state.thirdCategoryList.insert(0, {'id': 0, 'cate_name': '全部'});
    state.thirdCategorySelectedId = 0;
  }

  ///初始化二级分类列表
  void _initSubCategoryList(subCategoryList) {
    state.subCategoryList = subCategoryList.map((e) => e).toList();
    state.subCategoryList.insert(0, {'id': 0, 'cate_name': '全部'});
    state.currentSubCategoryId = 0;
  }

  /// 获取商品列表
  Future<void> getGoodsList() async {
    var data = await GoodsApi.getGoodsList(
      state.page,
      state.limit,
      cid: state.currentCategoryId,
      sid: state.currentSubCategoryId,
      tid: state.thirdCategorySelectedId,
      storeId: userService.user.value.belongStoreId,
    );
    state.goodsList = data ?? [];
    update();
  }

  void addGoodsToCart(int id) async {
    try {
      var data = await showAppBottomSheet(
        Get.context!,
        SkuView(),
        initController: () {
          Get.find<SkuController>().initWith(id, '0', isCart: true);
        },
      );
      EasyLoading.show(status: "添加购物车中...");
      if (data != null && (data as Map)['sku'] != null) {
        var sku = data['sku'];
        var productId = data['product_id'];
        var unique = sku['unique'];
        var num = data['num'] ?? 1;
        await CartApi.setCartNumV2(
          productId: productId,
          num: num,
          type: 1,
          unique: unique,
        );
      }
      await getCartCount();

      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "添加购物车失败");
    }
  }

  /// 获取购物车数量
  Future<void> getCartCount() async {
    var data = await CartApi.getCartCount();
    state.cartCount = data['count'] ?? 0;
    state.sumPrice = data['sum_price'].toString();
    state.cartListIds = data['ids'] ?? [];
    update();
  }

  void toCart() async {
    await showAppBottomSheet(
      Get.context!,
      AllGoodsCartView(),
      initController: () {
        Get.find<AllGoodsCartController>().init();
      },
    );
    await getCartCount();
  }

  void toGoodsDetail(id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
  }

  void openAllGoodsCategory() {
    state.isAllExpanded = !state.isAllExpanded;
    update();
  }

  void toPayment() async {
    try {
      EasyLoading.show(status: "去结算中...");

      /// 获取有效商品
      var validdata = await CartApi.getCartList(
        1,
        9999,
        storeId: userService.user.value.belongStoreId,
      );
      var valid = validdata['valid'] ?? [];
      var cartList = [];
      for (var item in valid) {
        var cart = item['cart'];
        cartList.addAll(cart);
      }
      if (cartList.isEmpty) {
        EasyLoading.showError("请选择商品");
        return;
      }
      EasyLoading.dismiss();

      Get.toNamed(
        AppRouters.mall_order_confirm,
        arguments: {'cartId': cartList.map((e) => e['id']).join(','), 'new': 0},
      );
    } catch (e) {
      showError(e, "去结算失败");
    }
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

  //三级分类列表
  var thirdCategoryList = [];

  // 三级分类选中索引
  var thirdCategorySelectedId = 0;

  //商品列表
  var goodsList = [];

  //当前页码
  var page = 1;

  //每页条数
  var limit = 10;

  //购物车数量
  var cartCount = 0;

  //价格统计
  var sumPrice = "0.00";

  //购物车列表ids
  var cartListIds = [];

  /// 全部展开
  var isAllExpanded = false;
}
