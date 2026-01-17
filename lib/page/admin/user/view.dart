import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controller.dart';

class AdminUserView extends GetView<AdminUserController> {
  @override
  Widget build(BuildContext context) {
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
                "门店用户数：200人",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 16),
            // 用户卡片
            Container(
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
                        child: Image.network(
                          "https://img.yzcdn.cn/vant/cat.jpeg",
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
                                  "不爱吃香菇",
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
                                    "黄金会员",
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
                              "16756766676",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              "ID: 24556",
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
                        "900",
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
                        onPressed: () {},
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
                        "黄金会员",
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
                        onPressed: () {},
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
                        "2023-10-23",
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
                        onPressed: () {},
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
                      onPressed: () {},
                      child: Text(
                        "删除客户",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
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
}
