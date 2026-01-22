import 'app.dart';
import 'app_bootstrap.dart';
import 'package:flutter/material.dart';
 
void main() async {    
  await appBootstrap(env: ".env-prod");
  runApp( const LiveApp());
} 