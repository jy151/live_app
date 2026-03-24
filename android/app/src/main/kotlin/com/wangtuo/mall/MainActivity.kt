package com.wangtuo.mall

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity(){
    private  var liveMessage: LiveMessage = LiveMessage();
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
//        liveMessage.setup(flutterEngine,context)
    }

}
