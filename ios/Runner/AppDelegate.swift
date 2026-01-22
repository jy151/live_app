import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    // 保存 LiveMessage 实例的强引用，防止被释放
    private var liveMessage: LiveMessage?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)
        
        // Register LiveMessage plugin 
        guard let controller = window?.rootViewController as? FlutterViewController else {
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        } 
        
            // 创建并保存 LiveMessage 实例
            let liveMessageInstance = LiveMessage()
            liveMessageInstance.setup(flutterEngine: controller.engine)
            self.liveMessage = liveMessageInstance
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}



//@main
//@objc class AppDelegate: FlutterAppDelegate {
//  override func application(
//    _ application: UIApplication,
//    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
//  ) -> Bool {
//    GeneratedPluginRegistrant.register(with: self)
//    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
//  }
//}


