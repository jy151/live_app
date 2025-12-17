import 'package:flutter/material.dart';

class FadeHeaderScaffold extends StatelessWidget {
  const FadeHeaderScaffold({
    super.key,
    required this.header,
    required this.body,
    this.title,
    this.headerHeight = 260,
    this.actions,
    this.backgroundColor = Colors.white,
  });

  final Widget header;
  final Widget body;
  final String? title;
  final double headerHeight;
  final List<Widget>? actions;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: backgroundColor,
            expandedHeight: headerHeight,
            title: title == null ? null : _buildTitle(),
            actions: actions,
            flexibleSpace: _buildFlexibleSpace(),
          ),
        ],
        body: _wrapBody(body),
      ),
    );
  }

  /// 标题淡入淡出
  Widget _buildTitle() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final top = constraints.biggest.height;

        final opacity =
        (1 - (top - kToolbarHeight) / (headerHeight - kToolbarHeight))
            .clamp(0.0, 1.0);

        return Opacity(
          opacity: opacity,
          child: Text(
            title!,
            style: const TextStyle(color: Colors.black),
          ),
        );
      },
    );
  }

  /// 头图区域
  Widget _buildFlexibleSpace() {
    return FlexibleSpaceBar(
      background: header,
    );
  }

  /// body 包装，避免必须是 ListView
  Widget _wrapBody(Widget child) {
    // 如果已经是可滚动的，直接返回
    if (child is ScrollView) {
      return child;
    }

    // 否则包一层 SingleChildScrollView
    return SingleChildScrollView(
      child: child,
    );
  }
}
