import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';


class AdminGoodsIntegralView extends GetView<AdminGoodsIntegralController> {
  @override
  Widget build(BuildContext context) {
    // 假设每个规格有一个TextEditingController


    return GetBuilder<AdminGoodsIntegralController>(
      builder: (controller) {
            final List<TextEditingController> pointControllers = List.generate(
      controller.state.list.length,
      (index) => TextEditingController(text: "${controller.state.list[index]['integral']}"),
    );
        return Scaffold(
          appBar: AppBar(
            title: Text("修改积分"),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  itemCount: controller.state.list.length, // 假设有2组规格
                  separatorBuilder: (_, __) => SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return Container(
                      color: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                "规格：",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black54,
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    "${controller.state.list[index]['suk']}",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                "兑换积分：",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black54,
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                    width: 100,
                                    child: TextField(
                                      controller: pointControllers[index],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        border: InputBorder.none,
                                        hintText: "请输入积分",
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
                  },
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
                      // 可通过 pointControllers[index].text 获取输入的积分
                      var list = [];
                      for (int i = 0; i < controller.state.list.length; i++) {
                        list.add({
                          'id': controller.state.list[i]['id'],
                          'integral': pointControllers[i].text,
                        });
                      }
                      controller.onSave(list);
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
    );
  }
}
