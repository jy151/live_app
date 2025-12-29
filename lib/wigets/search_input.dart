import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';

class SearchInput extends StatelessWidget {
  SearchInput({
    super.key,
    required this.hintText,
    this.tap,
    this.backgroundColor,
    this.borderColor,
    this.readOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.initialValue,
  });
  final String hintText;
  final Function? tap;
  final Color? backgroundColor;
  Color? borderColor;
  bool readOnly = false;
  Function(String)? onChanged;
  Function(String)? onSubmitted;
  String? initialValue;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 43,
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: borderColor ?? Color(0xffC66518), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            Assets.images.common.search.path,
            height: 16,
            width: 16,
            fit: BoxFit.fill,
          ),
          SizedBox(width: 5),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: initialValue),
              scrollPadding: EdgeInsets.zero,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
              onTap: () => tap?.call(),
              onChanged: (value) {
                onChanged?.call(value);
              },
              onSubmitted: (value) {
                onSubmitted?.call(value);
              },
              readOnly: readOnly,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.zero,
                hintText: hintText,
                isCollapsed: true, // 去掉默认高度
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
