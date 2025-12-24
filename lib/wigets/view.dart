import 'package:flutter/material.dart';

/// 确认对话框配置
class ConfirmDialogConfig {
  final String title;
  final String content;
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
      child: Text(
        config.content,
        style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
        textAlign: TextAlign.center,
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
          Navigator.of(context).pop();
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
