import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:live/page/mall/goods/sku/view.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:cached_network_image/cached_network_image.dart';

///商品选项
class GoodsItem extends StatelessWidget {
  GoodsItem({super.key, this.item = const {}, this.onTap, this.toCartCallBack});
  var item = {};
  final VoidCallback? onTap;
  final Function(dynamic)? toCartCallBack;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': item['id']});
            onTap?.call();
          },
          child: Container(
            padding: EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(9)),
                  ),
                  child: CachedNetworkImage(
                    progressIndicatorBuilder:
                        (
                          BuildContext context,
                          String url,
                          DownloadProgress progress,
                        ) => LoadingImage(width: double.infinity, height: 100),
                    errorWidget: (context, url, error) => Errorimage(),
                    imageUrl: item['image'] ?? "",
                    fit: BoxFit.fitWidth,
                  ),
                ),
                // SizedBox(height: 2),
                // Container(
                //   padding: EdgeInsets.all(2),
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.all(Radius.circular(2)),
                //     color: fromCssColor("#59CE32"),
                //   ),
                //   child: Text(
                //     "新品",
                //     style: TextStyle(color: Colors.white, fontSize: 12),
                //   ),
                // ),
                SizedBox(height: 2),

                Text(
                  "${item['store_name']}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                Builder(
                  builder: (context) {
                    if (item['store_label']?.isEmpty ?? true) {
                      return SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        SizedBox(height: 8),
                        SizedBox(
                          height: 20,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: item['store_label']?.length ?? 0,
                            itemBuilder: (context, index) {
                              var label = item['store_label'][index];

                              return Padding(
                                padding: const EdgeInsets.only(right: 3),
                                child: GoodsTag(
                                  text: label['label_name'] ?? "",
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      // TextSpan(text: "折后价 "),
                      TextSpan(
                        text: "¥ ${item['price']}",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(color: fromCssColor("#F15D39")),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 9,
          child: GestureDetector(
            onTap: () async {
              _toCart();
            },
            child: Image.asset(
              Assets.images.common.car.path,
              width: 28,
              height: 28,
            ),
          ),
        ),
      ],
    );
  }
 
  void _toCart() async {
    final AuthService authService = Get.find<AuthService>();
    try {
      if (!authService.isLogin.value) {
        Get.toNamed(AppRouters.auth_login);
        return;
      }
      var data = await showAppBottomSheet(
        Get.context!,
        SkuView(),
        initController: () {
          Get.find<SkuController>().initWith(item['id'], '0', isCart: true);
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
          unique: unique,
          type: 1,
        );
      }
      EasyLoading.dismiss();
      toCartCallBack?.call(data);
    } catch (e) {
      showError(e, "添加购物车失败");
    }
  }
}

/// 商品表情
class GoodsTag extends StatelessWidget {
  GoodsTag({super.key, this.text = ""});
  var text = "";
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fromCssColor("#FFEEE4"),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      child: Center(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10, color: fromCssColor("#F77924")),
        ),
      ),
    );
  }
}


///商品详情弹窗