import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';

class CategoryTagList extends StatefulWidget {
  const CategoryTagList({super.key});

  @override
  State<CategoryTagList> createState() => _CategoryTagListState();
}

class _CategoryTagListState extends State<CategoryTagList> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      itemBuilder: (index, context) => Padding(
        padding: EdgeInsets.only(right: 8),
        child: CategoryTagItem()
      ),
    );
  }
}


class CategoryTagItem extends StatefulWidget {
  const CategoryTagItem({super.key});

  @override
  State<CategoryTagItem> createState() => _CategoryTagItemState();
}

class _CategoryTagItemState extends State<CategoryTagItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Color.fromRGBO(185,185,185,0.14),
      ),
      child: Center(
        child: Text(
          "全职驼奶粉",
          style: TextStyle(
            color: fromCssColor("#606060"),
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

