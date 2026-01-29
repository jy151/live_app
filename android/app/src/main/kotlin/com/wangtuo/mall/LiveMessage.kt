package com.wangtuo.mall

import android.content.Context
import cn.hutool.core.date.DateTime
import cn.hutool.core.util.RandomUtil
import cn.hutool.crypto.SecureUtil
import cn.hutool.crypto.SecureUtil.sha256
import cn.hutool.json.JSONUtil
import com.aliyun.im.AliVCIMEngine
import com.aliyun.im.common.Error
import com.aliyun.im.interaction.ImAuth
import com.aliyun.im.interaction.ImGroupInfo
import com.aliyun.im.interaction.ImJoinGroupReq
import com.aliyun.im.interaction.ImJoinGroupRsp
import com.aliyun.im.interaction.ImLeaveGroupReq
import com.aliyun.im.interaction.ImLinkStateEvent
import com.aliyun.im.interaction.ImListRecentMessageReq
import com.aliyun.im.interaction.ImListRecentMessageRsp
import com.aliyun.im.interaction.ImLogLevel
import com.aliyun.im.interaction.ImLoginReq
import com.aliyun.im.interaction.ImMessage
import com.aliyun.im.interaction.ImMessageListener
import com.aliyun.im.interaction.ImSdkCallback
import com.aliyun.im.interaction.ImSdkConfig
import com.aliyun.im.interaction.ImSdkListener
import com.aliyun.im.interaction.ImSdkValueCallback
import com.aliyun.im.interaction.ImSendMessageToGroupReq
import com.aliyun.im.interaction.ImSendMessageToGroupRsp
import com.aliyun.im.interaction.ImSendMessageToUserReq
import com.aliyun.im.interaction.ImTokenCallback
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest


class LiveMessage {
    companion object {

        const val CHANNEL = "com.wangtuo.mall/liveMessage"
        //获取
        const val CONNECT_LISTEN = "com.wangtuo.mall/connect_listen"
        const val MESSAGE_LISTEN = "com.wangtuo.mall/message"
    }


    private var connect_event: EventChannel.EventSink? = null
    private var message_event: EventChannel.EventSink? = null
    private var messageListener: ImMessageListener? = null


    fun setup(flutterEngine: FlutterEngine,context: Context) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initSDK" -> {

                        val appId = call.argument<String>("appId") ?: ""
                        val appSign = call.argument<String>("appSign") ?: ""
                        // 调用 SDK 初始化
                        initSdk(context, appId, appSign)
                        result.success("ok")
                    }
                    "login" ->{
                        val userId = call.argument<String>("userId") ?: ""
                        val role = call.argument<String>("role") ?: ""
                        val appId = call.argument<String>("appId") ?: ""
                        val appKey = call.argument<String>("appKey") ?: ""
                        val username = call.argument<String>("username") ?: ""
                        val avatar = call.argument<String>("avatar") ?: ""

                        if (isLogin()){
                            AliVCIMEngine.instance().logout( object : ImSdkCallback {
                                override fun onSuccess() {
                                    login(result,userId,role,appId,appKey,username,avatar,context)
                                }
                                override fun onFailure(p0: Error?) {
                                    result.error("退出登录失败",null,null);
                                }
                            })
                        }else{
                            login(result,userId,role,appId,appKey,username,avatar,context)
                        }

                    }
                    "isLogin"->{

                        result.success(isLogin())
                    }
                    "isInited"->{
                        result.success(isInited())

                    }
                    "joinGroup"->{
                        val groupId = call.argument<String>("groupId") ?: ""
                        joinGroup(result = result, groupId = groupId)
                    }
                    "leaveGroup"->{
                        val groupId = call.argument<String>("groupId") ?: ""
                        leaveGroup(result = result, groupId = groupId)
                    }
                    "getRecentMessage"->{
                        val groupId = call.argument<String>("groupId") ?: ""
                        getRecentMessage(result = result, groupId = groupId)
                    }
                    "sendMessage"->{
                        val groupId = call.argument<String>("groupId") ?: ""
                        val message = call.argument<String>("message") ?: ""
                        val type = call.argument<Int>("type") ?: 888
                        sendMessage(result = result, groupId = groupId,message=message, type = type)
                    }
                }}

        // 直播状态
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CONNECT_LISTEN)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    // Flutter开始监听
                    connect_event = events
                }

                override fun onCancel(arguments: Any?) {
                    // Flutter取消监听
                    connect_event = null
                }
            })
        //群组消息
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, MESSAGE_LISTEN)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    // Flutter开始监听
                    message_event = events
                }

                override fun onCancel(arguments: Any?) {
                    // Flutter取消监听
                    message_event = null
                }
            })

    }






    /**
     * 初始化 SDK
     */
    fun initSdk(context: Context,appId: String,appSign: String){
        val config = ImSdkConfig()

        config.appId =appId //[必填]传空会返回初始化失败-2；请务必在创建应用后，将示例中的APP_ID替换为您应用的AppId，否则无法使用；
        config.appSign = appSign //[必填]传空会返回初始化失败-2；请务必在创建应用后，将示例中的APP_SIGN替换为您应用的AppSign，否则无法使用；
        config.logLevel = ImLogLevel.DEBUG //[选填]，指定Log日志可输出的最小等级，默认是ImLogLevel.DEBUG；若需要关闭Log日志，则设置为ImLogLevel.NONE；
        // 初始化返回非0，表示初始化失败，其中1001:重复初始化、1002:创建底层引擎失败、-1:底层重复初始化、-2:初始化配置信息有误
        val ret = AliVCIMEngine.instance().init(context, config)
        if (ret != 0){
            throw RuntimeException("初始化失败")
        }
        //开启连接监听
        AliVCIMEngine.instance().addSdkListener(object : ImSdkListener {
            override fun onConnecting() {
            }

            override fun onConnectSuccess() {
                if(messageListener != null){

                    AliVCIMEngine.instance().messageManager.removeMessageListener(messageListener);
                    messageListener=null;
                }

                messageListener =  object : ImMessageListener {
                    override fun onRecvC2cMessage(msg: ImMessage?) {
                    }

                    override fun onRecvGroupMessage(msg: ImMessage?, groupId: String?) {
                        message_event?.success(JSONUtil.toJsonStr(msg))
                    }

                    override fun onDeleteGroupMessage(msgId: String?, groupId: String?) {
                    }
                }

                //监听消息
                AliVCIMEngine.instance().messageManager.addMessageListener(messageListener)
            }

            override fun onConnectFailed(error: Error?) {

            }

            override fun onDisconnect(code: Int) {
            }

            // 登录token失效（如token过期）会通过该接口获取新的token，务必实现该接口
            override fun onTokenExpired(callback: ImTokenCallback?) {
                // 第一步，实现新token的生成，若需要网络请求等耗时操作，请务必抛到异步线程实现；
                // 第二步，若token生成失败，则通过 callback.onError() 回调错误信息；
                // 		若token生成成功，则通过 callback.onSuccess() 回调token信息；
            }

            override fun onReconnectSuccess(groupStatus: ArrayList<ImGroupInfo?>?) {
            }

            /**
             * v1.4.1版本开始，新增连接状态的回调：一共有4个状态
             * ImLinkState.IDLE：初始化状态；登录前，处于该状态；
             * ImLinkState.CONNECTING：连接中；登录中或断连重连中，处于该状态；
             * ImLinkState.CONNECTED：已连接；登录成功或断连重连成功，处于该状态；
             * ImLinkState.DISCONNECTED：已断连；因断网等异常情况导致断连，处于该状态；
             *
             * 可以结合各种连接状态的变化，增加相关交互提示；例如 CONNECTED -> DISCONNECTED，提示用户检查网络状态等
             */
            override fun onLinkStateEvent(event: ImLinkStateEvent) {
                val currentStateState = event.currentState
                connect_event?.success(currentStateState.name);
            }
        })
    }

    /**
     * 直播用户登录
     */
    fun login(result: MethodChannel.Result ,userId: String,role: String,appId : String, appKey:String,username: String,avatar: String,context: Context){

        val req = ImLoginReq()

        req.user.userId = userId

        //透传业务额外信息
        val data: MutableMap<String?, Any?> = HashMap<String?, Any?>()
        data["avatar"] = avatar
        data["userId"] = userId
        data["username"] = username
     
        req.user.userExtension = JSONUtil.toJsonStr(data)
        val nonce = DateTime.now().time.toString();
        val timestamp = DateTime.now().time;
        val appToken = sha256(appId + appKey  + userId + nonce + timestamp + role)
        req.userAuth = ImAuth(nonce, timestamp, role, appToken)


        AliVCIMEngine.instance().login(req, object :  ImSdkCallback{
            override fun onSuccess() {
                result.success("ok");
            }
            override fun onFailure(p0: Error?) {
                result.error("登录失败",null,null);
            }

        })
    }

    fun sha256(input: String): String {
        val bytes = input.toByteArray(Charsets.UTF_8)
        val md = MessageDigest.getInstance("SHA-256")
        val digest = md.digest(bytes)
        return digest.joinToString("") { "%02x".format(it) }
    }

    /**
     * 是否登录
     */
    fun isLogin(): Boolean {
      return  AliVCIMEngine.instance().isLogin;
    }

    /**
     * 是否初始化
     */
    fun isInited(): Boolean {
       return AliVCIMEngine.instance().isInited();
    }




    /**
     * 加入群组
     */
    fun joinGroup(result: MethodChannel.Result,groupId:String){
        checkAuth(result);
        val req = ImJoinGroupReq()
        req.groupId = groupId
        AliVCIMEngine.instance().groupManager.joinGroup(req, object : ImSdkValueCallback<ImJoinGroupRsp?> {
            override fun onSuccess(data: ImJoinGroupRsp?) {
                result.success("ok");
            }

            override fun onFailure(error: Error?) {
                 result.error("加入群组失败",null,null);
            }
        })
    }

    /**
     * 退出群组
     */
    fun leaveGroup(result: MethodChannel.Result,groupId:String){
        checkAuth(result);
         val req =  ImLeaveGroupReq();
        req.groupId = groupId;
        AliVCIMEngine.instance().groupManager.leaveGroup(req, object : ImSdkCallback {
            override fun onSuccess() {
                result.success("ok");
            }

            override fun onFailure(error: Error?) {
                throw RuntimeException("退出群组失败")
            }
        })
    }

    /**
     * 获取最近消息
     */
    fun getRecentMessage(result: MethodChannel.Result,groupId:String){
        val req  = ImListRecentMessageReq()
        req.groupId = groupId;
        AliVCIMEngine.instance().messageManager.listRecentMessage(req,object : ImSdkValueCallback<ImListRecentMessageRsp>{
            override fun onSuccess(message: ImListRecentMessageRsp?) {
                result.success(JSONUtil.toJsonStr(message?.messageList))
            }

            override fun onFailure(error: Error?) {
                result.error("获取失败",null,null);
            }

        })
    }

    /**
     * 发送消息
     */
    fun sendMessage(result: MethodChannel.Result,groupId:String, message: String,type: Int){
        val req = ImSendMessageToGroupReq();
        req.type = type;
        req.data = message;
        req.groupId = groupId;
        AliVCIMEngine.instance().messageManager.sendGroupMessage(req,object : ImSdkValueCallback<ImSendMessageToGroupRsp>{
            override fun onSuccess(p0: ImSendMessageToGroupRsp?) {
                result.success("ok")
            }

            override fun onFailure(p0: Error?) {
                result.error("发送失败",null,null);
            }
        })
    }

    /**
     * 验证是否登录或者初始化
     */
    fun  checkAuth(result: MethodChannel.Result){
        if (!isInited()){
            result.error("初始化失败",null,null);

        }
        if (!isLogin()  ){
            result.error("未登录","",null)

        }
    }
















}