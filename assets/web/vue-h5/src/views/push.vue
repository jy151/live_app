<template>
  <div>
    <div id="videoContainer"></div>
  </div>
</template>

<script lang="ts" setup>
import { AliRTSPusher } from 'aliyun-rts-pusher';
import {RtsClient} from "aliyun-rts-pusher/dist/rtsclient";
const pushClient : RtsClient = AliRTSPusher.createClient();
pushClient.setVideoQuality('720p_1');

window.startPreview2 = async ()=>{
  const videoEl = pushClient.setRenderView('videoContainer');
  videoEl.muted = true;
  // 打开摄像头
  await pushClient.startCamera();
// 打开麦克风
  await pushClient.startMicrophone();

}
/// 开始推流
window.pushLive = async (data) => {
  await pushClient.startPush(data.url);

}

///停止推流
window.stopPush = async () => {
   pushClient.stopPush();
}


///观众拉流



</script>

<style scoped>
#videoContainer{
  width: 100vw;
  height: 100vh;
}
</style>
