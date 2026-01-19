function hex(buffer) {
  const hexCodes = [];
  const view = new DataView(buffer);
  for (let i = 0; i < view.byteLength; i += 4) {
    const value = view.getUint32(i);
    const stringValue = value.toString(16);
    const padding = "00000000";
    const paddedValue = (padding + stringValue).slice(-padding.length);
    hexCodes.push(paddedValue);
  }
  return hexCodes.join("");
}
async function generateToken(appId, appKey, channelId, userId, timestamp) {
  const encoder = new TextEncoder();
  const data = encoder.encode(
    `${appId}${appKey}${channelId}${userId}${timestamp}`
  );
  const hash = await crypto.subtle.digest("SHA-256", data);
  return hex(hash);
}

function showToast(baseId, message) {
  $(`#${baseId}Body`).text(message);
  const toast = new bootstrap.Toast($(`#${baseId}`));
  toast.show();
}

// 填入您的应用ID 和 AppKey
const appId = "c154e250-1814-43fc-8957-b67063cacab2";
const appKey = "6a84f3ddec4396447c3247802e05aaa2";
AliRtcEngine.setLogLevel(0);
var aliRtcEngine;

var userInfos = [];

const remoteVideoElMap = {};
const right = document.querySelector("#right");

function removeRemoteVideo(userId) {
  const element = document.getElementById(`video_${userId}`);
  if (element) {
    element.remove();
    // 同时清理 remoteVideoElMap
    const vid = `camera_${userId}`;
    if (remoteVideoElMap[vid]) {
      aliRtcEngine?.setRemoteViewConfig(null, userId, 1);
      delete remoteVideoElMap[vid];
    }
  }
}

function listenEvents(anchorId, channelProfile) {
  if (!aliRtcEngine) {
    return;
  }



  // 监听远端用户上线
  aliRtcEngine.on("remoteUserOnLineNotify", (userId, elapsed) => {
    /// 添加用户上线事件
    handleWebViewEvent("addRemoteUser", userId);
    // 判断主播是否开播
  });

  // 监听远端用户下线
  aliRtcEngine.on("remoteUserOffLineNotify", (userId, reason) => {
    // 主播下播
    if (userId == anchorId) {
      handleWebViewEvent("removeLinkMicUser", userId);
    }

    /// 删除用户上线事件
    removeRemoteVideo(userId);
    handleWebViewEvent("removeRemoteUser", userId);

  });

  aliRtcEngine.on("bye", (code) => {
    // code 为原因码，具体含义请查看 API 文档
    console.log(`bye, code=${code}`);
  });

  aliRtcEngine.on(
    "videoSubscribeStateChanged",
    async (userId, oldState, newState, interval, channelId) => {


      const vid = `camera_${userId}`;
      // 处理示例
      if (newState === 3) {
        handleWebViewEvent("addLinkMicUser", userId);
        if (userId == anchorId && channelProfile == "interactive_live") {
          // 观看模式下主播放大视频
          var full = document.querySelector("#full");
          // 铺满全屏 cover 模式
          full.style.width = "100%";
          full.style.height = "100%";
          full.style.objectFit = "cover";
          full.style.objectPosition = "center";
          full.playsinline = true;
          full.muted = true;
          full.autoplay = true;
          aliRtcEngine.setRemoteViewConfig(full, userId, 1);
          return;
        }
        // alert("连麦模式其他人都小屏" + userId);
        const video = document.createElement("video");
        video.autoplay = true;
        video.className = "video";
        remoteVideoElMap[vid] = video;
        video.style.aspectRatio = "1/1";
        video.style.objectFit = "cover";
        video.style.objectPosition = "center";
        video.playsinline = true;
        video.muted = true;
        video.autoplay = true;

        // 创建容器 div，大小跟随视频
        const container = document.createElement("div");
        container.id = `video_${userId}`;
        container.style.position = "relative";
        container.style.display = "inline-block";
        container.style.aspectRatio = "1/1";
        container.style.width = "6rem"; // 与 .video 类的宽度一致
        container.style.height = "6rem";
        
        // 将 video 元素添加到容器
        container.appendChild(video);
        
        // 创建用户信息容器，定位在视频底部
        const userInfo = document.createElement("div");
        userInfo.style.position = "absolute";
        userInfo.style.bottom = "0.1rem";
        userInfo.style.left = "0.5rem";
        userInfo.style.right = "0.5rem";
        userInfo.style.display = "flex"; 
        userInfo.style.flexDirection = "row";
        userInfo.style.alignItems = "center";
        userInfo.style.gap = "0.5rem";
        userInfo.style.maxWidth = "calc(100% - 1rem)"; // 减去左右边距
      
        // 水平翻转
        userInfo.style.transform = "scaleX(-1)";
        
        
        // 创建头像（在左边）
        const avatarImg = document.createElement("img");
        avatarImg.id = `avatar_${userId}`;
        avatarImg.alt = "";
        avatarImg.style.width = "1rem";
        avatarImg.style.height = "1rem";
        avatarImg.style.borderRadius = "50%";
        avatarImg.style.objectFit = "cover";
        avatarImg.style.flexShrink = "0"; // 防止头像被压缩
        
        // 创建昵称（在右边，超出部分省略）
        const nicknameSpan = document.createElement("span");
        nicknameSpan.id = `nickname_${userId}`;
        nicknameSpan.style.color = "#fff";
        nicknameSpan.style.fontSize = "0.5rem";
        nicknameSpan.style.overflow = "hidden";
        nicknameSpan.style.textOverflow = "ellipsis";
        nicknameSpan.style.whiteSpace = "nowrap";
        nicknameSpan.style.flex = "1"; // 占据剩余空间
        nicknameSpan.style.minWidth = "0"; // 允许 flex 子元素缩小
        
        
        userInfo.appendChild(avatarImg);
        userInfo.appendChild(nicknameSpan); 
     
        container.appendChild(userInfo);
        
        // 将容器添加到右侧
        right.appendChild(container);
        aliRtcEngine.setRemoteViewConfig(video, userId, 1);
      } else if (newState === 1) {
        removeRemoteVideo(userId);
        handleWebViewEvent("removeLinkMicUser", userId);
      }
    }
  );

  aliRtcEngine.on("userVideoMuted", (uid, isMute) => {
    // 更新UI显示视频状态
    updateUserVideoMuteStatus(uid, isMute);
    if (uid == anchorId) {
      handleWebViewEvent("userVideoMuted", uid, isMute);
    }
  });

  aliRtcEngine.on(
    "screenShareSubscribeStateChanged",
    (userId, oldState, newState, interval, channelId) => {
      // oldState、newState 类型均为AliRtcSubscribeState，值包含 0（初始化）、1（未订阅）、2（订阅中）、3（已订阅）
      // interval 为两个状态之间的变化时间间隔，单位毫秒
      console.log(
        `频道 ${channelId} 远端用户 ${userId} 屏幕流的订阅状态由 ${oldState} 变为 ${newState}`
      );
      const vid = `screen_${userId}`;
      // 处理示例
      if (newState === 3) {
        const video = document.createElement("video");
        video.autoplay = true;
        video.className = "video";
        video.playsinline = true;
        video.muted = true;
        video.autoplay = true;
        remoteVideoElMap[vid] = video;
        right.appendChild(video);
        // 第一个参数传入 HTMLVideoElement
        // 第二个参数传入远端用户 ID
        // 第三个参数支持传入 1 （预览相机流）、2（预览屏幕共享流）
        // TODO 设置用户头像信息
        aliRtcEngine.setRemoteViewConfig(video, userId, 2);
        handleWebViewEvent("addLinkMicUser", userId);
      } else if (newState === 1) {
        removeRemoteVideo(userId);
        handleWebViewEvent("removeLinkMicUser", userId);
      }
    }
  );


  aliRtcEngine.on('connectionStatusChange', (status, reason) => {
    console.log('连接状态变化:', status, reason);
    switch (status) {
      case AliRtcEngine.AliRtcConnectionStatus.AliRtcConnectionStatusConnecting:
        handleWebViewEvent("connectionStatusChange",{status: "connecting", reason: reason});
        break;
      case AliRtcEngine.AliRtcConnectionStatus.AliRtcConnectionStatusConnected:
        handleWebViewEvent("connectionStatusChange",{status: "connected", reason: reason});
        break;
      case AliRtcEngine.AliRtcConnectionStatus.AliRtcConnectionStatusDisconnected:
        handleWebViewEvent("connectionStatusChange",{status: "disconnected", reason: reason});
        break;
      case AliRtcEngine.AliRtcConnectionStatus.AliRtcConnectionStatusReconnecting:
        handleWebViewEvent("connectionStatusChange",{status: "reconnecting", reason: reason});
        break;
      case AliRtcEngine.AliRtcConnectionStatus.AliRtcConnectionStatusFailed:
        handleWebViewEvent("connectionStatusChange",{status: "failed", reason: reason});
        break;
    }
  });



  
}

/// 离开频道 
async function leaveChannel() {
  //清除右侧所有视频
  right.innerHTML = "";
  // 离开频道
  await aliRtcEngine.leaveChannel();
  // 停止本地预览
  await aliRtcEngine.stopPreview();

  // 销毁实例
  aliRtcEngine.destroy();
  aliRtcEngine = undefined;
}

// 加入频道 interactive_live 互动直播（仅观看） communication(连麦模式)
async function joinChannel(data) {
  try {
    if (aliRtcEngine) {
      await leaveChannel();
    }
    // alert("joinChannel" + JSON.stringify(data));
    const { channelId, userId, channelProfile, anchorId, userName, avatar } = data;
    const timestamp = Math.floor(Date.now() / 1000) + 3600 * 3;
    aliRtcEngine = AliRtcEngine.getInstance();
    listenEvents(anchorId, channelProfile);
    const token = await generateToken(
      appId,
      appKey,
      channelId,
      userId,
      timestamp
    );
    ///连接模式 默认为
    aliRtcEngine.setChannelProfile(channelProfile);

    // iOS WebView 需要先设置本地预览，再加入频道
    if (channelProfile === "communication") {
      // 先设置本地预览视图
      var full = document.querySelector("#full");
      // 确保全屏 cover 模式
      full.style.width = "100%";
      full.style.height = "100%";
      full.style.objectFit = "cover";
      full.style.objectPosition = "center";
      aliRtcEngine.setLocalViewConfig("full", 1);
      // 启动本地预览（iOS WebView 必需，确保相机权限已授予）
      // try {
      //   await aliRtcEngine.startPreview();
      //   console.log("本地预览启动成功");
      // } catch (error) {
      //   console.error("启动本地预览失败:", error);
      //   // 如果启动预览失败，可能是权限问题
      //   alert("无法启动相机预览，请检查权限设置");
      // }
    }
    const extraData = {
      userId,
      userName,
      avatar,
    };

    // 加入频道（发布流会在 joinChannelResult 回调中处理）
    aliRtcEngine.joinChannel(
      {
        channelId,
        userId,
        appId,
        token,
        timestamp,
      },
      extraData

    );

    console.log(aliRtcEngine.remoteUsers)
    handleWebViewEvent("addLinkMicUser", userId);
  } catch (error) {
    alert(error.message);
    console.error(error);
  }
}

function handleWebViewEvent(type, data) {
  if (window.flutter_inappwebview) {
    try {
      return window.flutter_inappwebview.callHandler(type, data);
    } catch (error) {
      console.log("flutter_inappwebview callHandler error", error);
    }
  } else {
    console.log("flutter_inappwebview not found");
  }
}
 
function setUserInfos(data) {  
  userInfos = data['list'];



  userInfos.forEach(user => { 
    document.getElementById(`avatar_${user.uid}`).src = user.avatar;
    document.getElementById(`nickname_${user.uid}`).textContent = user.nickname;
  });
}


/// 切换摄像头
async function switchCamera(data) {
  const {index} = data;
  const cameras = await AliRtcEngine.getCameraList();
  const cameraId = cameras[index].deviceId;
  await aliRtcEngine.switchCamera(cameraId);
}
 
/// 关闭摄像头
async function enableCamera(data) {
  const {enable} = data;
  await aliRtcEngine.enableLocalVideo(enable);

}

/// 开关麦克风
async function enableMicrophone(data) {
  const {enable} = data;
  await aliRtcEngine.muteLocalMic(enable);
}