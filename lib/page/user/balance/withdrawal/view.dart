import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controller.dart';

class WithdrawalView extends GetView<WithdrawalController>{

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [

        ],
      ),
    );
  }


  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("提现", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}