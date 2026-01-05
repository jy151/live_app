import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';

class CategoryTagList extends StatefulWidget {
  CategoryTagList({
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
  State<CategoryTagList> createState() => _CategoryTagListState();
}

class _CategoryTagListState extends State<CategoryTagList> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.categoryList.length,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => Padding(
        padding: EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: () => widget.onChange?.call(index),
          child: CategoryTagItem(
            label: widget.categoryList[index][widget.lableKey] ?? '',
            select: widget.categoryList[index][widget.selectKey] ?? false,
          ),
        ),
      ),
    );
  }
}

class CategoryTagItem extends StatefulWidget {
  CategoryTagItem({
    super.key,
    this.label = '',
    this.select = false,
    this.borderRadius,
  });
  String label;
  bool select;
  BorderRadius? borderRadius;

  @override
  State<CategoryTagItem> createState() => _CategoryTagItemState();
}

class _CategoryTagItemState extends State<CategoryTagItem> {
  var statusese = {
    'select': {
      'labelStyle': TextStyle(color: fromCssColor("#C66518"), fontSize: 12),
      'backgroundColor': Color(0xffFF8E34).withOpacity(0.14),
    },
    'unselect': {
      'labelStyle': TextStyle(color: fromCssColor("#606060"), fontSize: 12),
      'backgroundColor': Color(0xffB9B9B9).withOpacity(0.14),
    },
  };

  @override
  Widget build(BuildContext context) {
    var status = widget.select ? statusese['select'] : statusese['unselect'];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
        color: status?['backgroundColor'] as Color,
      ),
      child: Center(
        child: Text(widget.label, style: status?['labelStyle'] as TextStyle),
      ),
    );
  }
}
