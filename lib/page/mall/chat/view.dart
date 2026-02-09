import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';


class ChatView extends GetView<ChatController> {
  UserService userService = Get.find();

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: GetBuilder<ChatController>(
        builder: (controller) {
          return Scaffold(
            backgroundColor: Color(0xfff7f7f7),
            appBar: _buildAppBar(),
            body: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        Builder(
                          builder: (context) {
                            if (controller.orderId > 0 &&
                                controller.order.isNotEmpty) {
                              var item = controller.order;
                              var status = item['_status'];
                              return GestureDetector(
                                onTap: () => controller.toOrderDetail(item),
                                child: Container(
                                  width: Get.width,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("订单号：${item['order_id']}"),
                                          Text(
                                            "${status['_title']}",
                                            style: TextStyle(
                                              color: Color(0xffFF6700),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8),
                                      GetBuilder<ChatController>(
                                        builder: (context) {
                                          return ListView.builder(
                                            itemCount: item['cartInfo'].length,
                                            padding: .zero,
                                            shrinkWrap: true,
                                            physics:
                                                NeverScrollableScrollPhysics(),
                                            itemBuilder: (context, index) {
                                              var cart =
                                                  item['cartInfo'][index];
                                              var productInfo =
                                                  cart['productInfo'];
                                              var attrInfo =
                                                  productInfo['attrInfo'];
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 8.0,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      height: 68,
                                                      width: 68,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6,
                                                            ),
                                                        image: DecorationImage(
                                                          image: CachedNetworkImageProvider(
                                                            "${attrInfo['image']}",
                                                          ),
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 8),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            "${productInfo['store_name']}",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                          Text(
                                                            "共${cart['cart_num']}件",
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          Row(
                                                            children: [
                                                              DefaultTextStyle(
                                                                style: TextStyle(
                                                                  color: Colors
                                                                      .grey,
                                                                  fontSize: 12,
                                                                ),
                                                                child: Text(
                                                                  attrInfo['suk'] ??
                                                                      '',
                                                                ),
                                                              ),
                                                              Spacer(),
                                                              Builder(
                                                                builder: (context) {
                                                                  // if (controller.state.type == 4) {
                                                                  //   return Row(
                                                                  //     children: [
                                                                  //       Assets.images.order.jf.image(
                                                                  //         width: 16,
                                                                  //         height: 16,
                                                                  //       ),
                                                                  //       SizedBox(width: 4),
                                                                  //       Text(
                                                                  //         "${item['pay_integral']}积分",
                                                                  //         style: TextStyle(color: fromCssColor("#F15D39")),
                                                                  //       ),
                                                                  //     ],
                                                                  //   );
                                                                  // }
                                                                  return Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text:
                                                                              "¥",
                                                                        ),
                                                                        TextSpan(
                                                                          text: getPriceUnit(
                                                                            cart['pay_price'],
                                                                            type:
                                                                                0,
                                                                          ),
                                                                          style: TextStyle(
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            fontSize:
                                                                                18,
                                                                          ),
                                                                        ),
                                                                        TextSpan(
                                                                          text:
                                                                              ".${getPriceUnit(cart['pay_price'], type: 1)}",
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    style: TextStyle(
                                                                      color: fromCssColor(
                                                                        "#F15D39",
                                                                      ),
                                                                    ),
                                                                  );
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      SizedBox(height: 8),
                                      //发货状态
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 10,
                                              ),
                                              width: Get.width,
                                              decoration: BoxDecoration(
                                                color: Color(0xfff5f5f5),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      "${status['_msg']} ",
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      style: TextStyle(
                                                        color: fromCssColor(
                                                          "#999999",
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  ImageIcon(
                                                    Assets.images.common.right
                                                        .provider(),
                                                    size: 16,
                                                    color: fromCssColor(
                                                      "#999999",
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 16),

                                          GestureDetector(
                                            onTap: () => controller.snedOrder(),
                                            child: Container(
                                              width: 80,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                color: Color(0xFFC66518),
                                                borderRadius:
                                                    BorderRadius.circular(33),
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                "发送",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            if (controller.productId > 0) {
                              return Container(
                                padding: EdgeInsets.all(16),
                                height: 104,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: CachedNetworkImage(
                                        height: 80,
                                        width: 80,
                                        imageUrl:
                                            controller.product['image'] ?? '',
                                        errorWidget: (context, url, error) =>
                                            Errorimage(),
                                        progressIndicatorBuilder:
                                            (context, url, progress) =>
                                                LoadingImage(),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: .start,
                                        children: [
                                          Builder(
                                            builder: (context) {
                                              if (controller.type == 2) {
                                                return Text(
                                                  controller.product['title'] ??
                                                      '',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                );
                                              }
                                              return Text(
                                                controller
                                                        .product['store_name'] ??
                                                    '',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              );
                                            },
                                          ),
                                          Text(
                                            controller.product['store_info'] ==
                                                        null ||
                                                    controller
                                                        .product['store_info']
                                                        .isEmpty
                                                ? '暂无介绍...'
                                                : controller
                                                      .product['store_info'],
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xff999999),
                                            ),
                                          ),
                                          Spacer(),

                                          Row(
                                            children: [
                                              Builder(
                                                builder: (context) {
                                                  if (controller.type == 2) {
                                                    return Text(
                                                      "${controller.product['integral']}积分",
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        color: Color(
                                                          0xffeb492f,
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                  return Text(
                                                    "¥ ${controller.product['price']}",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Color(0xffeb492f),
                                                    ),
                                                  );
                                                },
                                              ),
                                              Spacer(),
                                              GestureDetector(
                                                onTap: () => controller
                                                    .snedProduct(type: 5),
                                                child: Container(
                                                  width: 80,
                                                  height: 24,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFFC66518),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          33,
                                                        ),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    "发送",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return SizedBox.shrink();
                          },
                        ),
                        SizedBox(height: 32),
                        Expanded(
                          child: ListView.builder(
                            controller: controller.scrollController,
                            itemCount: controller.messageList.length,
                            itemBuilder: (context, index) {
                              try {
                                var item = controller.messageList[index];
                                return userService.user.value.uid == item['uid']
                                    ? _buildMeMessageItem(index, context)
                                    : _buildOtherMessageItem(index, context);
                              } catch (e) {
                                return SizedBox.shrink();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SafeArea(
                    top: false,
                    child: Container(
                      margin: EdgeInsets.only(bottom: 16),
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              focusNode: controller.focusNode,
                              controller: controller.messageController,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                contentPadding: EdgeInsets.all(0),
                                border: InputBorder.none,
                                hintText: "请输入内容",
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              controller.sendMessage(
                                controller.messageController?.text ?? '',
                              );
                            },
                            icon: Icon(Icons.send, color: Color(0xff1890ff)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  ///我的消息
  Widget _buildMeMessageItem(int index, BuildContext context) {
    var item = controller.messageList[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Builder(
                builder: (context) {
                  if (item['msn_type'] == 5 && item['productInfo'] != null) {
                    return _buildProductCard(
                      context,
                      product: item['productInfo'],
                    );
                  }
                  if ((item['msn_type'] == 6 || item['msn_type'] == 7) &&
                      item['orderInfo'].isNotEmpty) {
                    return _buildOrderCard(context, item: item['orderInfo']);
                  }
                  if (item['msn_type'] == 1) {
                    return _buildTextMessage(
                      item['msn'],
                      context,
                      color: Color.fromRGBO(14, 219, 147, 0.16),
                    );
                  }
                  return _buildTextMessage(item['msn'], context);
                },
              ),
              Text(
                formatWeChatTime(
                  DateTime.fromMillisecondsSinceEpoch(item['add_time'] * 1000),
                ),
                style: TextStyle(fontSize: 8, color: Color(0xff999999)),
              ),
            ],
          ),
          SizedBox(width: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: CachedNetworkImage(
              height: 36,
              width: 36,
              imageUrl: item['avatar'],
              errorWidget: (context, url, error) => Errorimage(),
              progressIndicatorBuilder: (context, url, progress) =>
                  LoadingImage(),
            ),
          ),
        ],
      ),
    );
  }

  ///其他消息
  Widget _buildOtherMessageItem(int index, BuildContext context) {
    var item = controller.messageList[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: CachedNetworkImage(
              height: 36,
              width: 36,
              imageUrl: item['avatar'],
              errorWidget: (context, url, error) => Errorimage(),
              progressIndicatorBuilder: (context, url, progress) =>
                  LoadingImage(),
            ),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(
                builder: (context) {
                  if (item['msn_type'] == 5) {
                    return _buildProductCard(context, product: item['product']);
                  }
                  if (item['msn_type'] == 1) {
                    return _buildTextMessage(
                      item['msn'],
                      context,
                      color: Color.fromRGBO(14, 219, 147, 0.16),
                    );
                  }
                  if (item['msn_type'] == 6 || item['msn_type'] == 7) {
                    return _buildOrderCard(context, item: item['orderInfo']);
                  }
                  return _buildTextMessage(item['msn'], context);
                },
              ),
              Text(
                formatWeChatTime(
                  DateTime.fromMillisecondsSinceEpoch(item['add_time'] * 1000),
                ),
                style: TextStyle(fontSize: 8, color: Color(0xff999999)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建文字消息
  Widget _buildTextMessage(
    String message,
    BuildContext context, {
    color = const Color(0xffe0e0e0),
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.7,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: Text(message),
    );
  }

  ///构建商品卡片
  Widget _buildProductCard(BuildContext context, {required var product}) {
    if (product.isEmpty) {
      return Container(
        width: 300,
        padding: EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "咨询商品",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Divider(height: 1, color: Color(0xffe0e0e0)),
            ),
            Text("商品已下架"),
          ],
        ),
      );
    }
    return GestureDetector(
      onTap: () => controller.toProductDetail(product['id']),
      child: Container(
        width: 300,
        padding: EdgeInsets.all(16),
        height: 144,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "咨询商品",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Divider(height: 1, color: Color(0xffe0e0e0)),
            ),
            Expanded(
              child: Row(
                children: [
                  CachedNetworkImage(imageUrl: product['image'] ?? ''),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          product['store_name'] ?? '',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          product['store_info'] == null ||
                                  product['store_info'].isEmpty
                              ? '暂无介绍...'
                              : product['store_info'],
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xff999999),
                          ),
                        ),
                        Spacer(),

                        Text(
                          "¥ ${product['price']}",
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xffeb492f),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, {required var item}) {
    var status = item['_status'];
    return GestureDetector(
      onTap: () => controller.toOrderDetail(item),
      child: Container(
        width: 300,
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("订单号：${item['order_id']}"),
                Text(
                  "${status['_title']}",
                  style: TextStyle(
                    color: Color(0xffFF6700),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            GetBuilder<ChatController>(
              builder: (context) {
                return ListView.builder(
                  itemCount: item['cartInfo'].length,
                  padding: .zero,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    var cart = item['cartInfo'][index];
                    var productInfo = cart['productInfo'];
                    var attrInfo = productInfo['attrInfo'];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Container(
                            height: 68,
                            width: 68,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              image: DecorationImage(
                                image: CachedNetworkImageProvider(
                                  "${attrInfo['image']}",
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  "${productInfo['store_name']}",
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  "共${cart['cart_num']}件",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Row(
                                  children: [
                                    DefaultTextStyle(
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                      child: Text(attrInfo['suk'] ?? ''),
                                    ),
                                    Spacer(),
                                    Builder(
                                      builder: (context) {
                                        // if (controller.state.type == 4) {
                                        //   return Row(
                                        //     children: [
                                        //       Assets.images.order.jf.image(
                                        //         width: 16,
                                        //         height: 16,
                                        //       ),
                                        //       SizedBox(width: 4),
                                        //       Text(
                                        //         "${item['pay_integral']}积分",
                                        //         style: TextStyle(color: fromCssColor("#F15D39")),
                                        //       ),
                                        //     ],
                                        //   );
                                        // }
                                        return Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(text: "¥"),
                                              TextSpan(
                                                text: getPriceUnit(
                                                  cart['pay_price'],
                                                  type: 0,
                                                ),
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 18,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    ".${getPriceUnit(cart['pay_price'], type: 1)}",
                                              ),
                                            ],
                                          ),
                                          style: TextStyle(
                                            color: fromCssColor("#F15D39"),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            SizedBox(height: 8),
            //发货状态
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              width: Get.width,
              decoration: BoxDecoration(
                color: Color(0xfff5f5f5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(
                    "${status['_msg']} ",
                    style: TextStyle(color: fromCssColor("#999999")),
                  ),

                  // Text("查看物流"),
                  Spacer(),
                  ImageIcon(
                    Assets.images.common.right.provider(),
                    size: 16,
                    color: fromCssColor("#999999"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("在线客服", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Color(0xfff7f7f7),
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
      actions: [
        TextButton(
          onPressed: () {
              Get.toNamed(AppRouters.setting_comments, arguments: "举报客服");
          },
          child: Text("举报", style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
