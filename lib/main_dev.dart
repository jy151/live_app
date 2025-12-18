import 'app.dart';
import 'app_bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:live/config/app_config.dart';

void main() async {
  await appBootstrap(env: ".env-dev");
  runApp(const LiveApp());
}
