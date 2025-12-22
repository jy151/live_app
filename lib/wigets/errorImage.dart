import 'package:flutter/material.dart';

class Errorimage extends StatelessWidget {
  const Errorimage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        minWidth: 20,
        minHeight: 80,
      ),
      color: Colors.grey.withOpacity(0.2),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 12, color: Colors.grey),
            Text("加载失败", style: TextStyle(fontSize: 8, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
