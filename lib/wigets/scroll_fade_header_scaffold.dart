import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// 一个可配置的 AppBar 渐变页面组件
///
/// - 当页面下滑到 [triggerOffset]（默认 30）时：
///   - AppBar 背景色从 [appBarInitialColor] 渐变到 [appBarCollapsedColor]
///   - 返回按钮颜色从 [leadingInitialColor] 渐变到 [leadingCollapsedColor]
///   - 标题颜色从 [titleInitialColor] 渐变到 [titleCollapsedColor]
///
/// 使用方式：把“头图 + 内容列表”等完整的滚动内容通过 [body] 传入，组件只负责根据滚动距离做 AppBar / 标题 / 返回按钮的颜色渐变。
class ScrollFadeHeaderScaffold extends StatefulWidget {
  const ScrollFadeHeaderScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.showLeading = true,
    this.backgroundColor = Colors.white,
    this.appBarInitialColor = Colors.transparent,
    this.appBarCollapsedColor = Colors.white,
    this.leadingInitialColor = Colors.white,
    this.leadingCollapsedColor = Colors.black,
    this.titleInitialColor = Colors.white,
    this.titleCollapsedColor = Colors.black,
    this.triggerOffset = 30.0,
  });

  /// 页面主体内容（可以包含头图、列表等完整内容）
  final Widget body;

  /// 标题文字
  final String? title;

  /// AppBar 右侧操作按钮
  final List<Widget>? actions;

  /// 是否显示默认返回按钮
  final bool showLeading;

  /// 背景色
  final Color backgroundColor;

  /// AppBar 初始背景色（未滚动）
  final Color appBarInitialColor;

  /// AppBar 收起时的背景色
  final Color appBarCollapsedColor;

  /// 返回按钮初始颜色
  final Color leadingInitialColor;

  /// 返回按钮收起时颜色
  final Color leadingCollapsedColor;

  /// 标题初始颜色
  final Color titleInitialColor;

  /// 标题收起时颜色
  final Color titleCollapsedColor;

  /// 从顶部滚动多少像素开始到完全收起的距离
  ///
  /// 例如：30 表示在顶部 0~30 之间完成所有渐变。
  final double triggerOffset;

  @override
  State<ScrollFadeHeaderScaffold> createState() =>
      _ScrollFadeHeaderScaffoldState();
}

class _ScrollFadeHeaderScaffoldState extends State<ScrollFadeHeaderScaffold> {
  final ValueNotifier<double> _progress = ValueNotifier(0);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 底层可滚动内容：完整 body（内部可以自己包含头图 + 列表等）
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: _wrapBody(widget.body),
            ),
          ),
          // 上层渐变 AppBar - 固定在顶部
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildOverlayAppBar(context),
          ),
        ],
      ),
    );
  }

  /// 顶部覆盖的 AppBar，只负责颜色和内容渐变，不参与滚动布局
  Widget _buildOverlayAppBar(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double barHeight = statusBarHeight + kToolbarHeight;

    return ValueListenableBuilder<double>(
      valueListenable: _progress,
      builder: (context, t, _) {
        final bgColor = Color.lerp(
          widget.appBarInitialColor,
          widget.appBarCollapsedColor,
          t,
        );

        final leadingColor = Color.lerp(
          widget.leadingInitialColor,
          widget.leadingCollapsedColor,
          t,
        );

        final titleColor = Color.lerp(
          widget.titleInitialColor,
          widget.titleCollapsedColor,
          t,
        );

        return Container(
          height: barHeight,
          padding: EdgeInsets.only(top: statusBarHeight),
          decoration: BoxDecoration(color: bgColor),
          child: NavigationToolbar(
            centerMiddle: true,
            leading: widget.showLeading
                ? IconButton(
                    icon: Icon(Icons.arrow_back, color: leadingColor),
                    onPressed: () => Navigator.maybePop(context),
                  )
                : const SizedBox(width: kToolbarHeight),
            middle: widget.title == null
                ? const SizedBox.shrink()
                : Text(
                    widget.title!,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: widget.actions == null
                ? const SizedBox(width: kToolbarHeight)
                : IconTheme(
                    data: IconThemeData(color: leadingColor),
                    child: DefaultTextStyle(
                      style: TextStyle(color: leadingColor),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.actions!,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  /// 监听滚动，按 [triggerOffset] 计算进度
  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    final offset = notification.metrics.pixels;
    final double t;

    if (offset <= 0) {
      t = 0.0;
    } else if (offset >= widget.triggerOffset) {
      t = 1.0;
    } else {
      t = offset / widget.triggerOffset;
    }

    if (_progress.value != t) {
      _progress.value = t;
    }

    return false;
  }

  /// body 支持任意 Widget
  Widget _wrapBody(Widget child) {
    if (child is ScrollView) return child;
    if (child is SmartRefresher) return child;
    return SingleChildScrollView(child: child);
  }
}
