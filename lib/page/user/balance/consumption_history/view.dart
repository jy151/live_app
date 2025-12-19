import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/wigets/category_list.dart';

import 'controller.dart';

class ConsumptionHistoryView extends GetView<ConsumptionHistoryController> {
  const ConsumptionHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CategoryItem(label: "全部", select: true),
                SizedBox(width: 50),
                CategoryItem(label: "消费"),
                SizedBox(width: 50),
                CategoryItem(label: "收益"),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (BuildContext context, int index) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: "11",style: TextStyle(fontSize: 20,fontWeight:FontWeight.w600 )),
                          TextSpan(text: "月",style: TextStyle(fontSize: 11)),

                        ])),
                        Icon(Icons.arrow_drop_down,size: 18,)
                      ],
                    ),
                  ),
                  ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: 10,
                    itemBuilder: (BuildContext context, int index) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.only(
                            left: 12,
                            right: 12,
                            top: 20,
                            bottom: 12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "余额支付120元购买商品",
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                "2021年11月23日",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(height: 2, color: Color(0xfff1f1f1)),
                      ],
                    ),
                  ),
                  Container(height: 6, color: Color(0xfff1f1f1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("账单明细", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
