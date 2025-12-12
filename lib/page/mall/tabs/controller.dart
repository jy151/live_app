import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TabsController extends GetxController{
  TabsState state = TabsState();
  var pageController = PageController(initialPage: 0);
  void changeTab(int index){
    state.tabIndex = index;
    update();
    pageController.jumpToPage(index);
  }

  void onPageChanged(int index) {
    state.tabIndex = index;
    update();
  }
}

class TabsState{
  int tabIndex = 0;


}