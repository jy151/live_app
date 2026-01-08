import 'package:get/get.dart';
import 'router/app_pages.dart';
import 'router/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class LiveApp extends StatelessWidget {
  const LiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshConfiguration(
      headerBuilder: () => MaterialClassicHeader(
        color: Color(0xffc05313),
      ), // Configure the default header indicator. If you have the same header indicator for each page, you need to set this
      footerBuilder: () => ClassicFooter(
        loadStyle: LoadStyle.ShowWhenLoading,
        noDataText: "没有更多数据了",
        failedText: "加载失败，点击重试",
        loadingText: "加载中...",
        idleText: "上拉加载",
        canLoadingText: "松开加载",
      ),
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: 'PingFang SC-Regular',
        ),
        builder: EasyLoading.init(),

        initialRoute: AppRouters.init,
        getPages: AppPages.getPages(),
      ),
    );
  }
}
