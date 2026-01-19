import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/router/app_routers.dart';

/// 构建输入框
Widget buildTextField({
  Function(String text)? onChanged,
  required String hitText,
  required String label,
  Widget? suffix,
  String? initValue,
  bool obscureText = false,
  TextInputType keyboardType = TextInputType.text,
}) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        height: 52,
        padding: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: BoxBorder.all(color: Colors.grey, width: 1),
          borderRadius: BorderRadius.circular(100),
        ),
        child: TextField(
          obscureText: obscureText,
          controller: TextEditingController(text: initValue),
          onChanged: onChanged,

          decoration: InputDecoration(
            contentPadding: EdgeInsets.all(0),
            border: InputBorder.none,
            hintText: hitText,
          ),
        ),
      ),
      Positioned(
        top: -10,
        left: 32,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8),
          color: Color.fromRGBO(255, 255, 255, 1),
          child: Text(label),
        ),
      ),
      Positioned.fill(
        right: 16,
        child: Align(
          alignment: Alignment.centerRight,
          child: suffix ?? SizedBox(),
        ),
      ),
    ],
  );
}

///用户协议
Widget buildAgreement({
  bool value = false,
  Function(bool value)? onChange,
  Function()? onUserAgreement,
  Function()? onPrivacyPolicy,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        GestureDetector(
          onTap: () => onChange?.call(!value),
          child: Builder(
            builder: (context) {
              return Container(
                height: 16,
                width: 16,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: BoxBorder.all(
                    color: Color.fromRGBO(198, 101, 20, 1),
                    width: 1,
                  ),
                ),
                child: value
                    ? Center(
                        child: Icon(
                          Icons.check,
                          size: 12,
                          color: Color.fromRGBO(198, 101, 20, 1),
                        ),
                      )
                    : null,
              );
            },
          ),
        ),
        SizedBox(width: 8),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "我已同意",
                style: TextStyle(color: Colors.grey),
              ),
              WidgetSpan(
                child: GestureDetector(
                  onTap: () {
                    onUserAgreement?.call();
                  },
                  child: Text(
                    "《用户协议》",
                    style: TextStyle(
                      color: Color.fromRGBO(198, 101, 20, 1),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              TextSpan( 
                text: "和",
                style: TextStyle(color: Colors.grey),
              ),
              WidgetSpan(
                child: GestureDetector(
                  onTap: () {
                    onPrivacyPolicy?.call();
                  },
                  child: Text(
                    "《隐私协议》",
                    style: TextStyle(
                      color: Color.fromRGBO(198, 101, 20, 1),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
