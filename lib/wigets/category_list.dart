import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';

/// 分类列表
class CategoryList extends StatefulWidget {
  CategoryList({
    super.key,
    this.categoryList = const [],
    this.lableKey = 'label',
    this.selectKey = 'select',
    this.onChange,
  });
  List categoryList;
  String lableKey;
  String selectKey;
  Function(int index)? onChange;
  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: widget.categoryList.length,
      itemBuilder: (BuildContext context, int index) => Padding(
        padding: const EdgeInsets.only(right: 20),
        child: GestureDetector(
          onTap: () => widget.onChange?.call(index),
          child: CategoryItem(
            label: widget.categoryList[index][widget.lableKey] ?? '',
            select: widget.categoryList[index][widget.selectKey] ?? false,
          ),
        ),
      ),
    );
  }
}

///分类选项
class CategoryItem extends StatefulWidget {
  CategoryItem({
    super.key,
    this.select = false,
    required this.label,
    this.labelStyle,
  });
  bool select = false;
  String label;
  TextStyle? labelStyle;

  @override
  State<CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<CategoryItem> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          widget.label,
          style:
              widget.labelStyle ??
              TextStyle(
                fontSize: 16,
                color: widget.select ? Colors.black : Colors.grey,
                fontWeight: widget.select ? FontWeight.bold : FontWeight.w400,
              ),
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Visibility(
              visible: widget.select,
              child: Container(
                height: 7,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      fromCssColor("#C76618"),
                      fromCssColor("#C76618").withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
