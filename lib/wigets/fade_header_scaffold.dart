import 'package:flutter/material.dart';

class FadeHeaderScaffold extends StatefulWidget {
  const FadeHeaderScaffold({
    super.key,
    required this.header,
    required this.body,
    this.title,
    this.headerHeight = 260,
    this.actions,
    this.showLeading = true,

    // AppBar 背景色
    this.appBarInitialColor = Colors.transparent,
    this.appBarCollapsedColor = Colors.white,

    // 返回按钮颜色
    this.leadingInitialColor = Colors.white,
    this.leadingCollapsedColor = Colors.black,

    // 标题颜色
    this.titleInitialColor = Colors.white,
    this.titleCollapsedColor = Colors.black,
  });

  final Widget header;
  final Widget body;
  final String? title;
  final double headerHeight;
  final List<Widget>? actions;
  final bool showLeading;

  final Color appBarInitialColor;
  final Color appBarCollapsedColor;
  final Color leadingInitialColor;
  final Color leadingCollapsedColor;
  final Color titleInitialColor;
  final Color titleCollapsedColor;

  @override
  State<FadeHeaderScaffold> createState() => _FadeHeaderScaffoldState();
}

class _FadeHeaderScaffoldState extends State<FadeHeaderScaffold> {
  final ValueNotifier<double> _progress = ValueNotifier(0);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        // ✅ 添加滚动物理特性，确保可以回弹
        physics: const BouncingScrollPhysics(),
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            elevation: 0,
            centerTitle: true,
            expandedHeight: widget.headerHeight,
            // ✅ 关键修复：让背景色随进度变化
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: false,
            // ✅ 添加这个属性，确保收起时有背景
            surfaceTintColor: Colors.transparent,
            // ✅ 强制移除默认阴影
            shadowColor: Colors.transparent,

            // 返回按钮
            leading: widget.showLeading
                ? ValueListenableBuilder<double>(
              valueListenable: _progress,
              builder: (_, t, __) {
                return IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Color.lerp(
                      widget.leadingInitialColor,
                      widget.leadingCollapsedColor,
                      t,
                    ),
                  ),
                  onPressed: () => Navigator.maybePop(context),
                );
              },
            )
                : null,

            // 标题
            title: widget.title == null
                ? null
                : ValueListenableBuilder<double>(
              valueListenable: _progress,
              builder: (_, t, __) {
                return Text(
                  widget.title!,
                  style: TextStyle(
                    color: Color.lerp(
                      widget.titleInitialColor,
                      widget.titleCollapsedColor,
                      t,
                    ),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),

            actions: widget.actions,

            // 🔥 核心：滚动进度 + 背景色控制
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                final double statusBarHeight = MediaQuery.of(context).padding.top;
                final double top = constraints.biggest.height;
                final double minHeight = kToolbarHeight + statusBarHeight;
                final double maxHeight = widget.headerHeight;

                /// 计算滚动进度
                /// 0.0 = 完全展开（透明）
                /// 1.0 = 完全收起（白色）
                double t;

                if (top >= maxHeight) {
                  // ✅ 在顶部或向上过度滚动 → 完全展开状态
                  t = 0.0;
                  debugPrint('🔵 展开: top=$top, maxHeight=$maxHeight, t=0.0');
                } else if (top <= minHeight) {
                  // ✅ 完全收起或向下过度滚动 → 完全收起状态
                  t = 1.0;
                  debugPrint('🔴 收起: top=$top, minHeight=$minHeight, t=1.0');
                } else {
                  // ✅ 中间过渡区域
                  t = 1.0 - ((top - minHeight) / (maxHeight - minHeight));
                  debugPrint('🟡 过渡: top=$top, t=$t');
                }

                // ✅ 确保更新通知
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_progress.value != t) {
                    _progress.value = t;
                  }
                });



                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // header 内容
                    widget.header,

                    // ✅ 修复：确保背景色完全覆盖
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: statusBarHeight + kToolbarHeight,
                      child: Container(
                        // ✅ 使用 ColoredBox 或确保 color 不为 null
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            widget.appBarInitialColor,
                            widget.appBarCollapsedColor,
                            t,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
        body: _wrapBody(widget.body),
      ),
    );
  }

  /// body 支持任意 Widget
  Widget _wrapBody(Widget child) {
    if (child is ScrollView) return child;
    return SingleChildScrollView(child: child);
  }
}