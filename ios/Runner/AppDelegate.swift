import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
      GeneratedPluginRegistrant.register(with: self)
      
    // Register LiveMessage plugin
    guard let controller = window?.rootViewController as? FlutterViewController else {
      return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    let liveMessage = LiveMessage() 
      liveMessage.setup(flutterEngine: controller.engine)
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
} 
