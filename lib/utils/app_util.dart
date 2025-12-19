import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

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

void showError(e, String defaultMessage) {
  if (e is DioException) {
    EasyLoading.showError(e.response?.data['msg']);
  } else {
    Logger().e(e);
  }
}
