import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';

class AppCheckbox extends StatelessWidget {
  AppCheckbox({super.key, required this.value, this.onChanged});
  bool value = true;
  Function(bool)? onChanged;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onChanged?.call(!value);
      },
      child: Builder(
        builder: (context) => value
            ? Image.asset(
                Assets.images.common.select.path,
                width: 16,
                height: 16,
              )
            : Image.asset(
                Assets.images.common.onSelect.path,
                width: 16,
                height: 16,
              ),
      ),
    );
  }
}
