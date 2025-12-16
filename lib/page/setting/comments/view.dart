import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';

import 'controller.dart';

class CommentsView extends GetView<CommentsController>{
  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }


  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("地址管理", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

}