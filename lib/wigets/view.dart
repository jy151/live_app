import 'dart:math';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

/// 确认对话框配置
class ConfirmDialogConfig {
  final String title;
  final String content;
  /// 自定义内容组件（如果不为空，优先使用它渲染内容）
  final Widget? contentWidget;
  final String confirmText;
  final String cancelText;
  final Color confirmColor;
  final Color cancelTextColor;
  final bool showCloseButton;
  final double borderRadius;
  final EdgeInsets? padding;

  const ConfirmDialogConfig({
    required this.title,
    required this.content,
    this.contentWidget,
    this.confirmText = '确定',
    this.cancelText = '取消',
    this.confirmColor = const Color(0xffFE6F09),
    this.cancelTextColor = Colors.grey,
    this.showCloseButton = true,
    this.borderRadius = 12.0,
    this.padding,
  });
}

class ConfirmView extends StatelessWidget {
  final ConfirmDialogConfig config;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;

  const ConfirmView({
    Key? key,
    required this.config,
    required this.onConfirm,
    this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(config.borderRadius),
      ),
      insetPadding: config.padding ?? EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(config.borderRadius),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            _buildHeader(context),
            // 内容区域
            _buildContent(),
            // 按钮区域
            _buildButtons(context),
          ],
        ),
      ),
    );
  }

  /// 构建标题栏
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Text(
              config.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          if (config.showCloseButton)
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
                if (onCancel != null) {
                  onCancel!();
                }
              },
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                child: Icon(Icons.close, size: 18, color: Colors.grey[600]),
              ),
            ),
        ],
      ),
    );
  }

  /// 构建内容区域
  Widget _buildContent() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: config.contentWidget != null
          ? config.contentWidget!
          : Html(
              data: config.content,
              style: {
                'body': Style(
                  fontSize: FontSize(16),
                  color: Color(0xff333333),
                ),
              },
            ),
    );
  }

  /// 构建按钮区域
  Widget _buildButtons(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(),
      child: Row(
        children: [
          // 取消按钮
          Expanded(child: _buildCancelButton(context)),
          SizedBox(width: 12),
          // 确定按钮
          Expanded(child: _buildConfirmButton(context)),
        ],
      ),
    );
  }

  /// 构建取消按钮
  Widget _buildCancelButton(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xffEBEBEB), width: 1),
      ),
      child: TextButton(
        onPressed: () {
          Navigator.of(context).pop();
          if (onCancel != null) {
            onCancel!();
          }
        },
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          config.cancelText,
          style: TextStyle(fontSize: 16, color: config.cancelTextColor),
        ),
      ),
    );
  }

  /// 构建确定按钮
  Widget _buildConfirmButton(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: config.confirmColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextButton(
        onPressed: () {
       
          onConfirm();
        },
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          config.confirmText,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// 显示确认对话框
Future<T?> showConfirmDialog<T>({
  required BuildContext context,
  required String title,
  required String content,
  String confirmText = '确定',
  String cancelText = '取消',

  Color confirmColor = const Color(0xffFE6F09),
  Color cancelTextColor = Colors.grey,
  bool showCloseButton = true,
  double borderRadius = 12.0,
  EdgeInsets? padding,
  required VoidCallback onConfirm,
  VoidCallback? onCancel,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ConfirmView(
      config: ConfirmDialogConfig(
        title: title,
        content: content,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        cancelTextColor: cancelTextColor,
        showCloseButton: showCloseButton,
        borderRadius: borderRadius,
        padding: padding,
      ),
      onConfirm: onConfirm,
      onCancel: onCancel,
    ),
  );
}

/// 显示自定义内容组件的确认对话框
Future<T?> showCustomConfirmDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  String confirmText = '确定',
  String cancelText = '取消',
  Color confirmColor = const Color(0xffFE6F09),
  Color cancelTextColor = Colors.grey,
  bool showCloseButton = true,
  double borderRadius = 12.0,
  EdgeInsets? padding,
  required VoidCallback onConfirm,
  VoidCallback? onCancel,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ConfirmView(
      config: ConfirmDialogConfig(
        title: title,
        content: '', // 文本内容留空，由自定义组件替代
        contentWidget: content,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        cancelTextColor: cancelTextColor,
        showCloseButton: showCloseButton,
        borderRadius: borderRadius,
        padding: padding,
      ),
      onConfirm: onConfirm,
      onCancel: onCancel,
    ),
  );
}

showRandomCodeDialog(
  BuildContext context, {
  required Function(bool) onConfirm,
  isback=false,
}) async {
  var code = "".obs;
  code.value = Random().nextInt(99).toString().padLeft(2, '0');
  String inputCode = '';

  return await Get.dialog(
    barrierDismissible: false,
    AlertDialog(
      content: Container(
        height: 200,
        width: Get.width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "身份验证 ",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text("请输入正确的验证码后，继续观看"),
            SizedBox(height: 16),
            Container(
              height: 52,
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) {
                        inputCode = value;
                      }, 
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: '请输入验证码',
                      ),
                    ),
                  ),
                  SizedBox(width: 5),
                  Container(height: 30, width: 1, color: Colors.grey),
                  SizedBox(width: 5),
                  Obx(
                    () => Text( 
                      "${code.value}",
                      style: TextStyle(
                        color: Color(0xffFF623C),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            ElevatedButton(
              onPressed: () {

                if(!isback && inputCode != code.value){
                  //刷新验证码
                  code.value = Random().nextInt(99).toString().padLeft(2, '0');
                  EasyLoading.showToast('验证码错误');
              
                }
                onConfirm(inputCode == code.value);
           
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(16),
                ),
                minimumSize: Size(190, 38),
                elevation: 0,
                backgroundColor: Color(0xffC66518),
              ),
              child: Text("确定"),
            ),
          ],
        ),
      ),
    ),
  );
}
