import 'package:get/get.dart';
import 'router/app_pages.dart';
import 'router/app_routers.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class LiveApp extends StatelessWidget {
  const LiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshConfiguration(
      headerBuilder: () => MaterialClassicHeader(color: Color(0xffc05313)),
      footerBuilder: () => ClassicFooter(
        loadStyle: LoadStyle.ShowWhenLoading,
        noDataText: "没有更多数据了",
        failedText: "加载失败，点击重试",
        loadingText: "加载中...",
        idleText: "上拉加载", 
        canLoadingText: "松开加载",
      ),
      child: GetMaterialApp(
        title: '望驼',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: 'PingFang SC-Regular',
        ),
        // 配置本地化支持，使日期选择器显示中文
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('zh', 'CN'), // 中文简体
          Locale('en', 'US'), // 英文（备用）
        ],
        locale: const Locale('zh', 'CN'), // 默认使用中文
        builder: EasyLoading.init(),
        initialRoute: AppRouters.init,
        getPages: AppPages.getPages(),
      ),
    );
  }
}
