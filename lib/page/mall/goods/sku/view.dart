import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SkuView extends GetView<SkuController> {
  static final String routeName = '/sku_view';

  SkuView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SkuController>(
      builder: (controller) {
        return Container(
          height: Get.height * 0.9,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadiusGeometry.only(
              topRight: Radius.circular(20),
              topLeft: Radius.circular(20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CachedNetworkImage(
                      errorWidget: (context, url, error) => Errorimage(),
                      imageUrl: controller.state.currentSku['image'] ?? '',
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: "¥"),
                            TextSpan(
                              text: getPriceUnit(
                                controller.state.currentSku['price'] ?? '',
                                type: 0,
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ".${getPriceUnit(controller.state.currentSku['price'] ?? '', type: 1)}",
                            ),
                          ],
                        ),
                        style: TextStyle(color: fromCssColor("#F15D39")),
                      ),

                      Text(
                        "库存：${controller.state.currentSku['stock'] ?? ''} ${controller.state.storeInfo['unit_name'] ?? '件'}",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              //规格
              SizedBox(height: 32),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,

                  itemCount: controller.state.productAttr.length,
                  itemBuilder: (context, index) => _buildProductAttr(index),
                ),
              ),
              // 地址选择
              Visibility(
                visible: !controller.state.isCart,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "收货方式",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        Visibility(
                          visible:
                              controller.state.storeInfo['relation_id'] != 0,
                          child: _buildTagItem(label: "到店审核", select: true),
                        ),
                        Visibility(
                          visible:
                              controller.state.storeInfo['relation_id'] == 0,
                          child: _buildTagItem(label: "邮寄", select: true),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    _buildAddress(),
                    SizedBox(height: 12),
                  ],
                ),
              ),
              //数量
              Row(
                children: [
                  Text(
                    "数量",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Spacer(),
                  Visibility(
                    visible: controller.state.num > 1,
                    child: GestureDetector(
                      onTap: () => controller.subNum(),
                      child: Image.asset(
                        Assets.images.common.minus.path,
                        width: 16,
                        height: 16,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "${controller.state.num}",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  GestureDetector(
                    onTap: () => controller.addNum(),
                    child: Image.asset(
                      Assets.images.common.add.path,
                      width: 16,
                      height: 16,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 74),
              SizedBox(
                width: Get.width,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10), // 圆角大小
                    ),
                    backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                    shadowColor: WidgetStateColor.transparent,
                  ),
                  onPressed: () => controller.confirm(),
                  child: Text(
                    "确认",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),

              SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  //规格列表
  Widget _buildProductAttr(int index) {
    var item = controller.state.productAttr[index];
    var attrValue = item['attr_value'] ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${item['attr_name'] ?? ''}",
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
        ),
        SizedBox(height: 8),
        //规格列表
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(attrValue.length ?? 0, (i) {
            var attr = attrValue[i]['attr'] ?? '';
            var select = controller.state.selectSku.contains(attr);
            return _buildTagItem(
              label: attr,
              select: select,
              onTap: (attr) => controller.selectSku(index, attr),
            );
          }),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  //收货方式
  Widget _buildAddress() {
    return Container(
      height: 76,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xffF9F9F9),
        borderRadius: BorderRadiusGeometry.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(Assets.images.common.local.path, width: 24, height: 24),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("湖南省长沙市岳麓区梅溪湖步步高鑫天气"),
                Text("张三  12029282938", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Center(
            child: ImageIcon(
              AssetImage(Assets.images.common.right.path),
              size: 24,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  //标签
  Widget _buildTagItem({
    bool select = false,
    required String label,
    Function? onTap,
  }) {
    var statuses = {
      'select': {
        'borderColor': 0xffC66518,
        'bgColor': 0xffFEF5F0,
        'labelColor': 0xffC66518,
      },
      'unSelect': {
        'borderColor': 0xffF6F6F6,
        'bgColor': 0xffF6F6F6,
        'labelColor': 0xff4B4B4B,
      },
    };
    var status = select ? statuses['select'] : statuses['unSelect'];

    return GestureDetector(
      onTap: () {
        onTap?.call(label);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        decoration: BoxDecoration(
          color: Color(status!['bgColor']!),
          border: Border.all(color: Color(status['borderColor']!)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(color: Color(status['labelColor']!)),
        ),
      ),
    );
  }
}
