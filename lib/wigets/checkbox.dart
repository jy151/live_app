import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';

class AppCheckbox extends StatelessWidget {
  AppCheckbox({super.key, required this.value});
  bool value = true;
  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => value
          ? Image.asset(Assets.images.common.select.path, width: 16, height: 16)
          : Image.asset(
              Assets.images.common.onSelect.path,
              width: 16,
              height: 16,
            ),
    );
  }
}
