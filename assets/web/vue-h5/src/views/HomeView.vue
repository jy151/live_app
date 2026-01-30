<template>

    <div class="w-screen h-screen relative">
        <div id="full" class="w-full h-full">
            <video :id="state.currentFullUid" muted class="video"></video>
        </div>
        <div id="right" class="flex flex-col absolute top-[8rem] right-[1rem]">
            <div v-for="user in state.currentMicUsers" :key="user">
                <video @click="handleFullVideo(user)" v-if="user !== state.currentFullUid" :id="user"
                    class="w-[6rem] h-[6rem] object-cover"></video>
            </div>
        </div>
        <div v-if="!isAnchorOnline && !isAnchor"
            class="absolute z-99999 w-full h-full flex items-center justify-center top-0 left-0">
            <div class="text-white text-2xl font-bold">
                <span>主播已下线，请稍后再来</span>
            </div>
        </div>
    </div>

</template>

<script setup lang="ts">
import { reactive, computed, watch, nextTick, onMounted } from 'vue';
import AliRtcEngine from 'aliyun-rtc-sdk';
import AliRtcBeautyPlugin from 'aliyun-rtc-sdk/dist/plugins/beautyPlugin';
import { useRoute } from 'vue-router';
const route = useRoute();

let config = reactive({
    appId: '', //阿里云appId
    appKey: '', //阿里云appKey
    anchorId: '', //主播id
    userId: '', //用户id
    channelId: '', //频道 ID
    licenseKey: '', //🈚美颜
    channelProfile: '',
    role: '', //角色
})

let timer;
let userList = [];


/// 页面状态
const state = reactive({
    ///当前放大用户ID
    currentFullUid: '',
    ///当前麦上用户 set
    currentMicUsers: [],
})

const isAnchor = computed(() => {
    return config.userId === config.anchorId;
});

/// 直播是否在线
const isAnchorOnline = computed(() => {
    return state.currentMicUsers.includes("remote_" + config.anchorId);
});





// 销毁 SDK
window.destroySdk = async () => {
    await window.aliRtcEngine.stopPreview();
    // 离开频道
    await window.aliRtcEngine.leaveChannel();
    // 销毁实例
    window.aliRtcEngine.destroy();
    window.aliRtcEngine = null;
}

// 离开直播
window.leaveLive = async () => {
    await window.aliRtcEngine.leaveChannel();
}

onMounted(() => {
    /// 设置必填参数
    config = route.query as {
        appId: string;
        appKey: string;
        anchorId: string;
        userId: string;
        channelId: string;
        licenseKey: string;
        channelProfile: string;
        role: string;
    };
    //   alert(config.channelProfile);
    // window.startLive({
    //     channelProfile: config.channelProfile,
    // });

    flutterCallHandler("initComplete", {});
});

/// 开启直播
window.startLive = async (data) => {
    try {
        userList = [];
        clearInterval(timer);
        let { channelProfile } = data;
        config.channelProfile = channelProfile;


        if (window.aliRtcEngine != null) {
            await window.destroySdk();
        }
        if (!config.appId || !config.appKey || !config.anchorId || !config.userId || !config.channelId) {
            //TODO 提示报错
            console.log('初始化 SDK 失败', data);
            return;
        }

        if (!isAnchor.value) {
            state.currentFullUid = "remote_" + config.anchorId;
        }
        // 创建引擎实例，可以保存至全局变量中
        window.aliRtcEngine = AliRtcEngine.getInstance();
      /// 开启美颜
      window.aliRtcEngine.enablePlugin(
          new AliRtcBeautyPlugin(),
          {
            /** 美颜licenseKey */
            licenseKey: config.licenseKey,

          }
      );

      listenEvents();



        const timestamp = Math.floor(Date.now() / 1000) + 3600 * 3;
        const token = await generateToken(config.appId, config.appKey, config.channelId, config.userId, timestamp);
        window.aliRtcEngine.setChannelProfile(channelProfile);

        console.log(`appId: ${config.appId}, channelId: ${config.channelId}, userId: ${config.userId}, token: ${token}`);
        await window.aliRtcEngine.joinChannel(
            {
                channelId: config.channelId,
                userId: config.userId,
                appId: config.appId,
                token: token,
                timestamp: timestamp,
            },
            config.userId
        );
        timer = setInterval(() => {
            flutterCallHandler('getRemoteUserList', userList);
        }, 1000);
        /// 只有连麦 或者直播的时候需要开启本地预览
        if (channelProfile === 'communication') {
            await window.aliRtcEngine.publishLocalVideoStream(true);
            /// 设置本地预览
            state.currentFullUid = "local_" + config.userId;
            state.currentMicUsers.push("local_" + config.userId);
            nextTick(() => {
                window.aliRtcEngine.setLocalViewConfig("local_" + config.userId, 1);
            })
        } else {
            //主播放大
            state.currentFullUid = "remote_" + config.anchorId;
        }

      flutterCallHandler("getCameraList", await AliRtcEngine.getCameraList());


    } catch (error) {
        console.error('开启直播失败', error);
        throw error;
    }

}




/// 判断是否支持SDK
window.isSupported = async () => {
    const checkResult = await AliRtcEngine.isSupported();
    return checkResult.support;
}

function getRemoteUserList() {
    return window.aliRtcEngine.remoteUsers.map(user => ({
        userId: user.userId,
        hasAudio: user.hasAudio,
        hasVideo: user.hasVideo,
        displayName: user.displayName,
        isVideoMuted: user.isVideoMuted,
        isAudioMuted: user.isAudioMuted,
    }));
};
const flutterCallHandler = (method, args) => {
    if (window.flutter_inappwebview == null) {
        console.warn('flutter_inappwebview 未定义，无法调用方法:', method);
        return;
    }
    window.flutter_inappwebview.callHandler(method, args);
}

function hex(buffer: any) {
    const hexCodes = [];
    const view = new DataView(buffer);
    for (let i = 0; i < view.byteLength; i += 4) {
        const value = view.getUint32(i);
        const stringValue = value.toString(16);
        const padding = '00000000';
        const paddedValue = (padding + stringValue).slice(-padding.length);
        hexCodes.push(paddedValue);
    }
    return hexCodes.join('');
}

///加入开始连麦
async function generateToken(appId: any, appKey: any, channelId: any, userId: any, timestamp: any) {
    const encoder = new TextEncoder();
    const data = encoder.encode(`${appId}${appKey}${channelId}${userId}${timestamp}`);

    const hash = await crypto.subtle.digest('SHA-256', data);
    return hex(hash);
}



function listenEvents() {
    window.aliRtcEngine.on('videoSubscribeStateChanged', (userId, oldState, newState, interval, channelId) => {
        console.log(`频道 ${channelId} 远端用户 ${userId} 订阅状态由 ${oldState} 变为 ${newState}`);
        ///添加
        if (newState === 3) {

            userList.push(userId);
            // 过滤重复
            if (state.currentMicUsers.includes("remote_" + userId)) {
                return;
            }
            flutterCallHandler("upMicUser", userId);
            state.currentMicUsers.push("remote_" + userId);
          if (userId == config.anchorId){
            handleFullVideo("remote_"+userId);
          }
        }
        ///删除
        if (newState === 1) {
            state.currentMicUsers = state.currentMicUsers.filter(user => user !== "remote_" + userId);
            userList = userList.filter(user => user !== userId);
            flutterCallHandler("downMicUser", userId);
            deleteFullUser(userId);
        }
    })
    window.aliRtcEngine.on('remoteUserOffLineNotify', (uid, reason) => {
        console.log('用户下线:', uid, '原因:', reason);
        // 根据下线原因进行不同处理
        switch (reason) {
            case AliRtcEngine.AliRtcUserOfflineReason.AliRtcUserOfflineQuit:
                state.currentMicUsers = state.currentMicUsers.filter(user => user !== "remote_" + uid);
                deleteFullUser(uid);
                break;
            case AliRtcEngine.AliRtcUserOfflineReason.AliRtcUserOfflineDropped:
                state.currentMicUsers = state.currentMicUsers.filter(user => user !== "remote_" + uid);
                deleteFullUser(uid);
                break;
            case AliRtcEngine.AliRtcUserOfflineReason.AliRtcUserOfflineKickedByServer:
                state.currentMicUsers = state.currentMicUsers.filter(user => user !== "remote_" + uid);
                deleteFullUser(uid);
                break;
        }


        window.aliRtcEngine.on('remoteUserOnLineNotify', (uid, elapsed) => {


        });

        window.aliRtcEngine.on('remoteUserOffLineNotify', (uid, reason) => {

        });


      window.aliRtcEngine.on('localDeviceException', (deviceType, exceptionType, message) => {
        alert("localDeviceException本地设备异常：" + message + " 类型：" + deviceType + " 异常类型：" + exceptionType);
      });

      window.aliRtcEngine.on('remoteVideoAutoPlayFail', (uid) => {
        alert("remoteVideoAutoPlayFail远程用户音频自动播放失败，用户ID：" + uid);
      });
      window.aliRtcEngine.on('remoteVideoPlayError', (uid) => {
        alert("remoteVideoAutoPlayFail远程用户音频自动播放失败，用户ID：" + uid);
      });
    });


    /// 删除大屏下麦用户
    function deleteFullUser(uid: string) {
        /// 如果下线的是主播 那么直播模式切换成连麦观看
        if (uid === config.anchorId) {
            window.startLive({
                channelProfile: 'interactive_live',
            });
            state.currentFullUid = "remote_" + config.anchorId;
            return;
        }
        console.log(isAnchor.value, state.currentFullUid, "remote_" + uid);
        ///主播视角处理
        if (isAnchor.value && state.currentFullUid === "remote_" + uid) {
            // alert("主播视角处理");
            handleFullVideo("local_" + config.userId);
        }
        ///观众视角处理
        if (!isAnchor.value && state.currentFullUid === "remote_" + uid) {
            // alert("观众视角处理");
            handleFullVideo("remote_" + config.anchorId);
        }
    }


    /// 远程用户视频播放出错
    window.aliRtcEngine.on('remoteVideoPlayError', (uid, reason) => {
        console.log(`用户 ${uid} 视频播放出错:`, reason);
    });
}

watch(() => state.currentMicUsers, (newVal, oldVal) => {
    /// 获取新增进来的用户 或者删除的用户

    /// 先刷新 ui 再设置视频
    nextTick(() => {
        newVal.forEach(user => {
            if (user.startsWith("remote_")) {

                window.aliRtcEngine.setRemoteViewConfig(user, user.split("_")[1], 1);
            }
            if (user.startsWith("local_")) {
                window.aliRtcEngine.setLocalViewConfig(user, 1);
            }
        });
    })

}, { deep: true });
/// 设置放大的用户
async function handleFullVideo(user: string) {
    // 切换播放
    var temp = state.currentFullUid;
    state.currentFullUid = user;
    nextTick(() => {

        if (temp.includes("remote_")) {
            window.aliRtcEngine.setRemoteViewConfig(temp, temp.split("_")[1], 1);
        }
        if (temp.includes("local_")) {
            window.aliRtcEngine.setLocalViewConfig(temp, 1);
        }
        if (user.includes("remote_")) {
            window.aliRtcEngine.setRemoteViewConfig(user, user.split("_")[1], 1);
        }
        if (user.includes("local_")) {
            window.aliRtcEngine.setLocalViewConfig(user, 1);
        }


    })

}


/// 切换相机
window.switchCamera = async (data) => {
    let { index } = data;
    let cameraList = await AliRtcEngine.getCameraList();
    await window.aliRtcEngine.switchCamera(cameraList[index].deviceId);
}

window.setBeauty = async (data) => {
    let { whitening, smoothnessLevel } = data;
    await window.aliRtcEngine.enablePlugin(
        new AliRtcBeautyPlugin(),
        {
            /** 美颜licenseKey */
            licenseKey: 'fPOwbBtZKiwFmTJTl47ec7168cbd3494dbb3399c752d529a2',
            /** 基础美颜设置 */
            basicBeauty: {
                /** 美白系数 */
                whitening: 1,

            },
        }
    );
}

// 关闭美颜

window.closeBeauty = async () => {

}


//翻转封装摄像头
window.switchCamera = async (data) => {
  await window.aliRtcEngine.switchCamera(data['deviceId']);
}


/// 继续设置美颜
window.setBeautyEffect = async (data)=>{
  let {whiteningLevel,smoothnessLevel} = data;
  await window.aliRtcEngine.setBeautyEffect(false,{
    whiteningLevel: 0,
    smoothnessLevel: 0,
  });
  await window.aliRtcEngine.setBeautyEffect(true, {
    whiteningLevel: whiteningLevel,
    smoothnessLevel: smoothnessLevel,
  });

  let beautyAvailable = window.aliRtcEngine.isBeautyAvailable();
  let beautyEnabled = window.aliRtcEngine.isBeautyEnabled();
  console.log(`没有是否生效：${beautyAvailable}, 是否开启：${beautyEnabled}, 美白等级：${whiteningLevel}, 光滑等级：${smoothnessLevel}`);
  // setTimeout(async ()=>{
  //   await window.aliRtcEngine.setBeautyEffect(false);
  //   console.log(`关闭美颜效果${beautyAvailable}, 是否开启：${beautyEnabled}`);
  // },3000)

}

</script>

<style scoped>
.video {
    width: 100%;
    height: 100%;
    object-fit: cover;
    display: block;
    background-color: #000;
    transform: scaleX(-1);

}

/* 仅本地摄像头镜头做水平翻转（id 以 local_ 开头） */
video[id^="local_"] {}
</style>
