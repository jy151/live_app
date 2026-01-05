import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class LoadingImage extends StatelessWidget {
  LoadingImage({super.key, this.width, this.height});
  double? width;
  double? height;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.all(Radius.circular(9)),
      ),
      width: width,
      height: height,
      child: Center(child: CupertinoActivityIndicator()),
    );
  }
}
