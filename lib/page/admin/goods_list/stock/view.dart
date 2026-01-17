import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controller.dart';

class AdminGoodsStockView extends GetView<AdminGoodsStockController> {
  @override
  Widget build(BuildContext context) {
    // 假设有两个规格，每个规格有独立的入库/出库选择和数量输入框
    final List<TextEditingController> stockControllers = List.generate(
      2,
      (index) => TextEditingController(),
    );
    final List<RxInt> stockType = List.generate(
      2,
      (index) => 0.obs,
    ); // 0:入库, 1:出库

    Widget buildSpecItem(int index) {
      return Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  "规格：",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "这里是规格的名称",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Text(
                  "剩余库存：",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "3000",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Text(
                  "修改库存：",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                Obx(
                  () => Row(
                    children: [
                      Radio<int>(
                        value: 0,
                        groupValue: stockType[index].value,
                        onChanged: (v) => stockType[index].value = v!,
                        activeColor: Color(0xffc66518),
                      ),
                      Text("入库", style: TextStyle(fontSize: 16)),
                      SizedBox(width: 12),
                      Radio<int>(
                        value: 1,
                        groupValue: stockType[index].value,
                        onChanged: (v) => stockType[index].value = v!,
                        activeColor: Color(0xffc66518),
                      ),
                      Text("出库", style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Text(
                  "库存：",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 140,
                      child: TextField(
                        controller: stockControllers[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                          border: InputBorder.none,
                          hintText: "填写库存的数量",
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("修改库存"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: 2,
              separatorBuilder: (_, __) => SizedBox(height: 8),
              itemBuilder: (context, index) => buildSpecItem(index),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xffc66518),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  // 保存操作
                  // stockControllers[index].text 获取输入数量
                  // stockType[index].value 获取入库/出库类型
                },
                child: Text(
                  "保存",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      backgroundColor: Color(0xFFF7F8FA),
    );
  }
}
