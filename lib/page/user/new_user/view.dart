import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/fade_header_scaffold.dart';

import 'controller.dart';

class NewUserView extends GetView<NewUserController>{

  @override
  Widget build(BuildContext context) {
    return FadeHeaderScaffold(
      title: '新人专享', 
      headerHeight: 226,
      header: Image.asset(
        Assets.images.newUser.bg.path,
        fit: BoxFit.fitWidth,
      ), body: Container(),
      
    );
  }
}