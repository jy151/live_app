import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';


class IntegralOrderView extends GetView<IntegralOrderController> {
  const IntegralOrderView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('积分订单', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}