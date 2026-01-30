
<template>
<div class="w-screen h-screen">
  <video id="local-full" muted class="video"></video>
</div>
</template>
<script setup lang="ts">

import {onMounted, reactive,} from "vue";
import { useRoute, useRouter } from 'vue-router'
import AliRtcEngine from "aliyun-rtc-sdk";

import AliRtcBeautyPlugin from "aliyun-rtc-sdk/dist/plugins/beautyPlugin";
const route = useRoute()
let config = reactive({
  appId: '', //阿里云appId
  appKey: '', //阿里云appKey
  anchorId: '', //主播id
  userId: '', //用户id
  channelId: '', //频道 ID
  licenseKey:'' //🈚美颜
})


const flutterCallHandler = (method,args)=>{
  if (window.flutter_inappwebview == null) {
    console.warn('flutter_inappwebview 未定义，无法调用方法:', method);
    return;
  }
  window.flutter_inappwebview.callHandler(method, args);
}

onMounted(()=>{
  /// 设置必填参数
  config = route.query as {
    appId: string;
    appKey: string;
    anchorId: string;
    userId: string;
    channelId: string;
    licenseKey: string;
  };
  window.startPreview(null);
});
/// 初始化 SDK
window.startPreview = async () => {
  if (window.aliRtcEngine != null) {
    await window.destroySdk();
  }
  window.aliRtcEngine = AliRtcEngine.getInstance();
  /// 开启美颜
  window.aliRtcEngine.enablePlugin(
      new AliRtcBeautyPlugin(),
      {
        /** 美颜licenseKey */
        licenseKey: config.licenseKey,

      }
  );

  const timestamp = Math.floor(Date.now() / 1000) + 3600 * 3;
  const token = await generateToken(config.appId, config.appKey, config.channelId, config.userId, timestamp);
  window.aliRtcEngine.setChannelProfile("communication");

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
  ///视频预览不推送流量
  await window.aliRtcEngine.publishLocalVideoStream(false);
  window.aliRtcEngine.setLocalViewConfig("local-full", 1);
  flutterCallHandler("getCameraList", await AliRtcEngine.getCameraList());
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




///加入开始连麦
async function generateToken(appId: any, appKey: any, channelId: any, userId: any, timestamp: any) {
  const encoder = new TextEncoder();
  const data = encoder.encode(`${appId}${appKey}${channelId}${userId}${timestamp}`);

  const hash = await crypto.subtle.digest('SHA-256', data);
  return hex(hash);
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
</style>
