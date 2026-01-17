//
//  LiveMessage.swift
//  Runner
//
//  Created by song on 2025/12/31.
//

import Foundation
import Flutter
import AliVCInteractionMessage
import CommonCrypto
import SwiftyJSON

class LiveMessage: NSObject  {
    
 
    static let CHANNEL = "com.wangtuo.mall/liveMessage"
    static let CONNECT_LISTEN = "com.wangtuo.mall/connect_listen"
    static let MESSAGE_LISTEN = "com.wangtuo.mall/message"
    
    var connectEventSink: FlutterEventSink?
    var messageEventSink: FlutterEventSink?
    private var messageListener: MessageListenerImpl? 
    
    func setup(flutterEngine: FlutterEngine) {
        // MethodChannel
        let methodChannel = FlutterMethodChannel(
            name: LiveMessage.CHANNEL,
            binaryMessenger: flutterEngine.binaryMessenger
        )
        
        methodChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }
            
            switch call.method {
            case "initSDK":
                let args = call.arguments as? [String: Any] 
                let appId = args?["appId"] as? String ?? ""
                let appSign = args?["appSign"] as? String ?? ""
                self.initSDK(appId: appId, appSign: appSign, result: result)
            case "login":
                let args = call.arguments as? [String: Any]
                let userId = args?["userId"] as? String ?? ""
                let role = args?["role"] as? String ?? "" 
                let appId = args?["appId"] as? String ?? ""
                let appKey = args?["appKey"] as? String ?? ""
                let username = args?["username"] as? String ?? ""
                let avatar = args?["avatar"] as? String ?? ""
                if(self.isLogin()){
                    AliVCIMEngine.shared().logout { error in
                        if let error = error {
                             // 失败
                            result(FlutterError(code: " LOGIN_OUT_ERROR", message: "登录出失败",details:""))
       
                         } else {
                             // 成功
                             self.login(userId: userId, role: role, appId: appId, appKey: appKey, username: username,avatar:avatar, result: result)

                         }
                           
                    }
                   

                }else{
                    self.login(userId: userId, role: role, appId: appId, appKey: appKey, username: username,avatar:avatar, result: result)
                }
           
                
            case "isLogin":
                result(self.isLogin())
                
            case "loginOut":
              self.loginout(result: result)
                
            case "isInited":
                // 使用异步方式调用，避免阻塞 
               
                result(self.isInited())
             
                
            case "joinGroup":
                let args = call.arguments as? [String: Any]
                let groupId = args?["groupId"] as? String ?? ""
                self.joinGroup(groupId: groupId, result: result)
                
            case "leaveGroup":
                let args = call.arguments as? [String: Any]
                let groupId = args?["groupId"] as? String ?? ""
                self.leaveGroup(groupId: groupId, result: result)
                
            case "getRecentMessage":
                let args = call.arguments as? [String: Any]
                let groupId = args?["groupId"] as? String ?? ""
                self.getRecentMessage(groupId: groupId, result: result)
                 
            case "sendMessage":
                let args = call.arguments as? [String: Any]
                let groupId = args?["groupId"] as? String ?? ""
                let message = args?["message"] as? String ?? ""
                let type = args?["type"] as? Int ?? 888
                self.sendMessage(groupId: groupId, message: message,type: type, result: result)
                
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        // EventChannel for connection state
        let connectEventChannel = FlutterEventChannel(
            name: LiveMessage.CONNECT_LISTEN,
            binaryMessenger: flutterEngine.binaryMessenger
        )
        
        connectEventChannel.setStreamHandler(ConnectStreamHandler(liveMessage: self))
        
        // EventChannel for messages
        let messageEventChannel = FlutterEventChannel(
            name: LiveMessage.MESSAGE_LISTEN,
            binaryMessenger: flutterEngine.binaryMessenger
        )
        
        messageEventChannel.setStreamHandler(MessageStreamHandler(liveMessage: self))
    }
     
    // MARK: - SDK Methods
    
    private func loginout (result: @escaping FlutterResult){
  
        
        
    }
    
    private func initSDK(appId: String, appSign: String, result: @escaping FlutterResult) {
        // setup初始化
        let config = AliVCIMEngineConfig()
        // 设备id，可以使用该系统方法进行获取
        config.deviceId = UIDevice.current.identifierForVendor?.uuidString ?? ""
        // [必填]传空会返回初始化失败-2；请务必在创建应用后，将示例中的APP_ID替换为您应用的AppId，否则无法使用
        config.appId = appId
        // [必填]传空会返回初始化失败-2；请务必在创建应用后，将示例中的APP_SIGN替换为您应用的AppSign，否则无法使用
        config.appSign = appSign
        // 在Debug时设置
        config.logLevel = .debug
        
        // 初始化返回非0，表示初始化失败，其中1001:重复初始化、1002:创建底层引擎失败、-1:底层重复初始化、-2:初始化配置信息有误
        let ret = AliVCIMEngine.shared().setup(config)
        print("API - setup result: \(ret)")
        
        if ret != 0 {
            var errorMessage = "初始化失败"
            switch ret {
            case 1001:
                errorMessage = "重复初始化"
            case 1002:
                errorMessage = "创建底层引擎失败"
            case -1:
                errorMessage = "底层重复初始化"
            case -2:
                errorMessage = "初始化配置信息有误"
            default:
                errorMessage = "初始化失败，错误码: \(ret)"
            }
            result(FlutterError(code: "INIT_FAILED", message: errorMessage, details: "errorCode: \(ret)"))
            return
        }
        
        // 添加监听
        AliVCIMEngine.shared().addListener(self)
        
        result("ok")
    }
    
    private func login(userId: String, role: String, appId: String, appKey: String, username: String, avatar: String, result: @escaping FlutterResult) {
        // 当前app登录的用户id，最长64位，仅限于A~Z,a~z, 0~9及"-", 不能包含其他字符
    
        let user = AliVCIMUser()
        user.userId = userId
        
        // 用户扩展信息，可以是头像、昵称等封装为json字符串
        let userExtension: [String: Any] = ["username": username,"userId":userId,"avatar":avatar]
        if let jsonData = try? JSONSerialization.data(withJSONObject: userExtension),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            user.userExtension = jsonString
        } else {
            user.userExtension = "{}"
        }
        
        // Generate auth token
        let nonce = String(Date().timeIntervalSince1970 * 1000)
        let timestamp = Int64(Date().timeIntervalSince1970 * 1000)
        let tokenString = appId + appKey + userId + nonce + String(timestamp) + role
        let appToken = sha256(tokenString)
        
        // 服务端返回timestamp值
        let auth = AliVCIMAuthToken()
        auth.timestamp = Int(timestamp) // 服务端返回timestamp值
        auth.nonce = nonce // 服务端返回nonce值
        auth.role = role // admin角色，可以创建/关闭群组，如果不需要可以设置为空
        auth.token = appToken // 服务端返回token值
        
        let req = AliVCIMLoginReq()
        req.currentUser = user
        req.authToken = auth
        
        AliVCIMEngine.shared().login(req) { error in
            if let error = error {
                print("API - login result: \(error.localizedDescription)")
                result(FlutterError(code: "LOGIN_FAILED", message: "登录失败", details: error.localizedDescription))
            } else {
                print("API - login result: success")
                // 登录成功
                result("ok")
            }
        }
    }
    
    private func isLogin() -> Bool {
        return AliVCIMEngine.shared().isLogin()
    }
    
    private func isInited() -> Bool {
        // 直接调用 SDK 方法
        // 注意：如果 SDK 未初始化，此方法可能返回 false 或抛出异常
        let engine = AliVCIMEngine.shared()
        let result = engine.isInited()
        print("API - isInited: \(result)")
        return result
    }
    
    private func joinGroup(groupId: String, result: @escaping FlutterResult) {
        guard checkAuth(result: result) else { return }
        
        let req = AliVCIMJoinGroupReq()
        req.groupId = groupId
        
        AliVCIMEngine.shared().getGroupManager()!.joinGroup(req) { rsp, error in
            if let error = error {
                result(FlutterError(code: "JOIN_GROUP_FAILED", message: "加入群组失败", details: error.localizedDescription))
            } else {
                result("ok")
            }
        }
    }
    
    private func leaveGroup(groupId: String, result: @escaping FlutterResult) {
        guard checkAuth(result: result) else { return }
        
        let req = AliVCIMLeaveGroupReq()
        req.groupId = groupId
        
        AliVCIMEngine.shared().getGroupManager()!.leaveGroup(req) { error in
            if let error = error {
                result(FlutterError(code: "LEAVE_GROUP_FAILED", message: "退出群组失败", details: error.localizedDescription))
            } else {
                result("ok")
            }
        }
    }
    
    private func getRecentMessage(groupId: String, result: @escaping FlutterResult) {
        guard let messageManager = AliVCIMEngine.shared().getMessageManager() else {
            result(FlutterError(code: "GET_MESSAGE_FAILED", message: "消息管理器未初始化", details: nil))
            return
        }
        
        let req = AliVCIMListRecentMessageReq()
        req.groupId = groupId
        
        messageManager.listRecentMessage(req) { rsp, error in
            if let error = error {
                result(FlutterError(code: "GET_MESSAGE_FAILED", message: "获取失败", details: error.localizedDescription))
            } else {
                if let messageList = rsp?.messageList {
                    // 使用 SwiftyJSON 直接序列化消息列表为 JSON 字符串
                    let jsonArray = messageList.map { self.messageToJSON($0) }
                    let json = JSON(jsonArray)
                    result(json.rawString() ?? "[]")
                } else {
                    result("[]")
                }
            }
        }
    }
    
    private func sendMessage(groupId: String, message: String,type: Int, result: @escaping FlutterResult) {
        guard let messageManager = AliVCIMEngine.shared().getMessageManager() else {
            result(FlutterError(code: "SEND_MESSAGE_FAILED", message: "消息管理器未初始化", details: nil))
            return
        }
        
        let req = AliVCIMSendMessageToGroupReq()
        req.type = Int32(type)
        req.data = message
        req.groupId = groupId
        
        messageManager.sendGroupMessage(req) { rsp, error in
            if let error = error {
                result(FlutterError(code: "SEND_MESSAGE_FAILED", message: "发送失败", details: error.localizedDescription))
            } else {
                result("ok")
            }
        }
    }
    
    private func checkAuth(result: @escaping FlutterResult) -> Bool {
        if !isInited() {
            result(FlutterError(code: "NOT_INITED", message: "初始化失败", details: nil))
            return false
        }
        if !isLogin() {
            result(FlutterError(code: "NOT_LOGIN", message: "未登录", details: nil))
            return false
        }
        return true
    }
    
    // MARK: - Helper Methods
    
    private func sha256(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return "" }
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &hash)
        }
        return hash.map { String(format: "%02x", $0) }.joined()
    }
    
    // MARK: - JSON Helper Methods
    
    /// 将消息对象转换为 JSON 字符串（对应 Android: JSONUtil.toJsonStr(msg)）
    private func messageToJsonString(_ message: AliVCIMMessage) -> String {
        let json = messageToJSON(message)
        return json.rawString() ?? "{}"
    }
    
    /// 将消息对象转换为 SwiftyJSON 对象
    private func messageToJSON(_ message: AliVCIMMessage) -> JSON {
        var dict: [String: Any] = [:]
        dict["messageId"] = message.messageId 
        dict["groupId"] = message.groupId ?? ""
        dict["sender"] = ["userId":message.sender.userId,"userExtension":message.sender.userExtension]
        dict["type"] = message.type
        dict["data"] = message.data 
        dict["timestamp"] = message.timestamp
        return JSON(dict)
    }
    

}

// MARK: - Stream Handlers

private class ConnectStreamHandler: NSObject, FlutterStreamHandler {
    weak var liveMessage: LiveMessage?
    
    init(liveMessage: LiveMessage) {
        self.liveMessage = liveMessage
    }
    
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        liveMessage?.connectEventSink = events
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        liveMessage?.connectEventSink = nil
        return nil
    } 
}

private class MessageStreamHandler: NSObject, FlutterStreamHandler {
    weak var liveMessage: LiveMessage?
    
    init(liveMessage: LiveMessage) {
        self.liveMessage = liveMessage
    }
    
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        liveMessage?.messageEventSink = events
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        liveMessage?.messageEventSink = nil
        return nil
    }
}

// MARK: - AliVCIMEngineListenerProtocol
// 处理回调事件

extension LiveMessage: AliVCIMEngineListenerProtocol {
    func onIMEngineConnecting() {
        print("Event - onIMEngineConnecting")
    }
    
    func onIMEngineConnectSuccess() {
        print("Event - onIMEngineConnectSuccess")
        
        // 必须确保已经初始化，否则会返回空值
        guard let messageManager = AliVCIMEngine.shared().getMessageManager() else {
            print("Warning: MessageManager is not initialized")
            return
        }
        
        // Remove old listener if exists (对应 Android 的逻辑)
        if let oldListener = messageListener {
            messageManager.removeListener(oldListener)
            messageListener = nil
        }
        
        // Add new message listener (对应 Android 的逻辑：在 onConnectSuccess 时添加消息监听)
        messageListener = MessageListenerImpl { [weak self] message in
            guard let self = self else { return }
            if let message = message {
                // 对应 Android: message_event?.success(JSONUtil.toJsonStr(msg))
                // 直接使用 SwiftyJSON 将消息对象转换为 JSON 字符串
                let jsonString = self.messageToJsonString(message)
                self.messageEventSink?(jsonString)
            }
        }
        
        // 在适当的时机（例如进入房间后，且完成登录后）添加消息操作事件监听器
        // 对应 Android: AliVCIMEngine.instance().messageManager.addMessageListener(messageListener)
        if let listener = messageListener {
            messageManager.addListener(listener)
        }
    }
    
    func onIMEngineConnectFailed(_ error: Error?) {
        print("Event - onIMEngineConnectFailed error: \(error?.localizedDescription ?? "")")
    }
    
    func onIMEngineDisconnect(_ type: AliVCIMEngineDisconnectType) {
        print("Event - onIMEngineDisconnect: \(type.rawValue)")
    }
    
    func onIMEngineTokenExpired(_ fetchAuthTokenBlock: @escaping AliVCIMFetchAuthTokenBlock) {
        print("Event - onIMEngineTokenExpired")
        // 需要你的服务端集成后，并提供给客户端的获取鉴权信息接口，客户端通过该接口返回后获取nonce和token
        // 对应 Android: onTokenExpired 回调
        // 第一步，实现新token的生成，若需要网络请求等耗时操作，请务必抛到异步线程实现；
        // 第二步，若token生成失败，则通过 callback.onError() 回调错误信息；
        // 若token生成成功，则通过 callback.onSuccess() 回调token信息；
        // TODO: 实现 token 刷新逻辑
    }
    
    /**
     * v1.4.1版本开始，新增连接状态的回调：一共有4个状态
     * AliVCIMEngineLinkState_idle：初始化状态；登录前，处于该状态；
     * AliVCIMEngineLinkState_connecting：连接中；登录中或断连重连中，处于该状态；
     * AliVCIMEngineLinkState_connected：已连接；登录成功或断连重连成功，处于该状态；
     * AliVCIMEngineLinkState_disconnected：已断连；因断网等异常情况导致断连，处于该状态；
     *
     * 可以结合各种连接状态的变化，增加相关交互提示；例如 connected -> disconnected，提示用户检查网络状态等
     * 对应 Android: onLinkStateEvent
     */
    func onIMEngineLinkStateEvent(_ event: AliVCIMLinkStateEvent) {
        print("Event - onIMEngineLinkStateEvent: \(event)")
        // 对应 Android: connect_event?.success(currentStateState.name)
        let stateName = String(describing: event.currentState)
        connectEventSink?(stateName)
    }
}

// MARK: - Message Listener Implementation
// 处理消息事件 AliVCIMMessageListenerProtocol

private class MessageListenerImpl: NSObject, AliVCIMMessageListenerProtocol {
    private let onMessage: (AliVCIMMessage?) -> Void
    
    init(onMessage: @escaping (AliVCIMMessage?) -> Void) {
        self.onMessage = onMessage
    }
    
    // 收到其他用户发来的单聊消息
    func onIMReceivedC2CMessage(_ message: AliVCIMMessage) {
        print("Event - onIMReceivedC2CMessage: \(message)")
        // Handle C2C messages if needed
    }
    
    // 收到群聊消息
    func onIMReceivedGroupMessage(_ message: AliVCIMMessage) {
        print("Event - onIMReceivedGroupMessage: \(message)")
        onMessage(message)
    }
    
    // 消息被撤回/删除
    func onIMDeleteMessage(_ messageId: String, groupId: String) {
        print("Event - onIMDeleteMessage: \(messageId) groupId: \(groupId)")
        // Handle message deletion if needed
    }
}
