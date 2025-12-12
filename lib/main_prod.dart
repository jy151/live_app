import 'package:flutter/material.dart';
import 'app.dart';
import 'app_bootstrap.dart';
import 'config/app_config.dart';

void main() async {
  await appBootstrap(env: ".env-prod");
  runApp(const LiveApp());
}