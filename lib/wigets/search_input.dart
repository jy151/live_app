import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';

class SearchInput extends StatelessWidget {
    SearchInput({super.key,required this.hintText,this.tap,this.backgroundColor, this.borderColor,this.readOnly= false});
   final String hintText;
   final Function? tap;
   final Color? backgroundColor;
   Color? borderColor;
   bool readOnly = false;



  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: EdgeInsets.symmetric(
        horizontal: 16,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: borderColor ?? Color(0xffC66518),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(Assets.images.common.search.path,height: 16,width: 16,),
          SizedBox(width: 5),
          Expanded(
            child: Center(
              child: TextField(
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,

                ),
                onTap: ()=>tap?.call(),
                readOnly: readOnly,
                decoration: InputDecoration(
                  hintText: hintText,

                  border: InputBorder.none,
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}
