import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:live/page/setting/protocol/controller.dart';

class ProtocolView extends GetView<ProtocolController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProtocolController>(
      builder: (context) {
        return Scaffold(
          appBar: _buildAppBar(),
          body: SingleChildScrollView(
            child: Html(data: Get.arguments['content']),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      elevation: 0,
      title: Text(
        '${Get.arguments['title']}',
        style: TextStyle(color: Colors.black),
      ),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
