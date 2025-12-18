import 'package:flutter/material.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

Future<T?> showAppBottomSheet<T extends Object?>(
  BuildContext context,
  Widget widget,
) async => await showMaterialModalBottomSheet<T>(
  clipBehavior: Clip.hardEdge,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadiusGeometry.only(
      topRight: Radius.circular(20),
      topLeft: Radius.circular(20),
    ),
  ),
  context: context,
  builder: (context) => widget,
);
