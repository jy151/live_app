import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';






class AdminUserView extends GetView<AdminUserController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminUserController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Color(0xfff9f9f9),
          appBar: AppBar(
            title: Text("用户管理"),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Color(0xfff9f9f9),
            foregroundColor: Colors.black,
          ),
        
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // 搜索框
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xffc66518), width: 1),
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 12),
                      Icon(Icons.search, color: Color(0xffc66518)),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: (value) {
                            controller.state.nickname = value;

                          },

                          onSubmitted: (value) {
                            controller.onRefresh();
                          },
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "请输入用户id",
                            hintStyle: TextStyle(color: Colors.grey),
                            isDense: true,
                          ),
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                // 用户数
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "门店用户数：${controller.state.count}人",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 16),
                Expanded(
                  child: SmartRefresher(
                    controller: controller.refreshController,
                    onRefresh: controller.onRefresh,
                    onLoading: controller.onLoading,
                    enablePullDown: true,
                    enablePullUp: true,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                    
                         
                      itemCount: controller.state.list.length,
                      itemBuilder: (context, index)             // 用户卡片
                    {
                      var item = controller.state.list[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 16),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 头像
                              ClipRRect(
                                borderRadius: BorderRadius.circular(32),
                                child: CachedNetworkImage(
                                   imageUrl: item['avatar'] ?? '',
                                  errorWidget: (context, url, error) => Errorimage(),
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 12),
                              // 用户信息
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          item['nickname'] ??'',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Color(0x1Ac66518),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            item['level'] ?? '',
                                            style: TextStyle(
                                              color: Color(0xffc66518),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      item['phone'] ?? '',
                                      style: TextStyle(
                                        color: Colors.black87,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      "ID: ${item['uid']}",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Text("TA的积分：", style: TextStyle(fontSize: 16)),
                              Text(
                                "${item['integral'] ?? 0}",
                                style: TextStyle(fontSize: 16, color: Colors.black87),
                              ),
                              Spacer(),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Color(0xffc66518)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 0,
                                  ),
                                ),
                                onPressed: () {
                                  showIntegralDialog(context, item['uid']);
                                },
                                child: Text(
                                  "赠送积分",
                                  style: TextStyle(color: Color(0xffc66518)),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text("TA的等级：", style: TextStyle(fontSize: 16)),
                              Text(
                                "${ item['level'] }",
                                style: TextStyle(fontSize: 16, color: Colors.black87),
                              ),
                              Spacer(),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Color(0xffc66518)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 0,
                                  ),
                                ),
                                onPressed: () {
                                  showLeveBottomSheet(context, item['uid']);
                                },
                                child: Text(
                                  "调整等级",
                                  style: TextStyle(color: Color(0xffc66518)),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Text("会员结束日期：", style: TextStyle(fontSize: 16)),
                              Text(
                                "${item['expiration_time'] ?? '暂无数据'}",
                                style: TextStyle(fontSize: 16, color: Colors.black87),
                              ),
                              Spacer(),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Color(0xffc66518)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 0,
                                  ),
                                ), 
                                onPressed: () {
                                  showDateBottomSheet(context, item['uid'],item['expiration_time']); 
                                },
                                child: Text(
                                  "调整日期",
                                  style: TextStyle(color: Color(0xffc66518)),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xffc66518),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                controller.deleteUser(item['uid']);
                              },
                              child: Text(
                                "删除客户",
                                style: TextStyle(fontSize: 18, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );}),
                  ),
                )
        
              ],
            ),
          ),
        );
      }
    );
  }

  showLeveBottomSheet(BuildContext context,var uid) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16),
              Text("调整等级"),
              SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: controller.state.levelList.length,
                itemBuilder: (context, index) {
                  var item = controller.state.levelList[index];
                  return GestureDetector(
                    onTap: () {
                      controller.updateLevel(uid, item['id']);
                    },
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Text(item['name'] ?? '', style: TextStyle(fontSize: 16, color: Colors.black87))),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );

  }

    showIntegralDialog(BuildContext context, var uid) {
    final TextEditingController _controller = TextEditingController(text: "");

    showDialog( 
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 40),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 标题
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Center(
                    child: Text(
                      "修改兑换积分",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade300),
                SizedBox(height: 16),

                // 输入框
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    filled: true,
                    fillColor: const Color(0xFFF7F7F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // 底部按钮
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: const Color(0xFFE0E0E0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 10),
                          foregroundColor: Colors.black87,
                          backgroundColor: Colors.white,
                        ),
                        child: Text("取消"),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // TODO: 调用接口修改积分，例如：
                          // controller.updateIntegral(uid, int.tryParse(_controller.text) ?? 0);
                          controller.updateIntegral(uid, int.tryParse(_controller.text) ?? 0);
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDB7A1B), // 参照设计图的橙色
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 10),
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: Text("确定"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  showDateBottomSheet(BuildContext context, var uid,var expiration_time) async {
    DateTime selectedDate = expiration_time != null ? DateTime.parse(expiration_time) : DateTime.now();
    var now = DateTime.now();
    final result = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => Container(
          height: 300,
          color: Colors.white,
          child: Column(
            children: [
              // 按钮栏
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xffE5E5E5), width: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        '取消',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(selectedDate);
                      },
                      child: Text(
                        '确定',
                        style: TextStyle(
                          color: Color(0xffFE6F09),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 日期选择器
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: now,
                  minimumDate: now,
                  maximumDate: DateTime(2100),
                  onDateTimeChanged: (DateTime value) {
                    setState(() {
                      selectedDate = value;
                    }); 
                  },
                ),
              ),
            ], 
          ),
        ),
      ),
    );
    
    // 如果用户点击了确定，result 会是选中的日期
    if (result != null) {
      controller.updateDate(uid, result);
    }
  }

  
}
