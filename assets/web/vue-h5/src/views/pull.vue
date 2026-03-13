<script setup lang="ts">
import Aliplayer from 'aliyun-aliplayer';
import 'aliyun-aliplayer/build/skins/default/aliplayer-min.css';


var player = new Aliplayer({
  id: 'J_prismPlayer',
  license: {
    // 使用在准备工作中获取到的网站域名domain和License Key
    domain: "example.com", // 申请 License 时填写的域名
    key: "example-key" // 申请成功后，在控制台可以看到 License Key
  }
});




</script>

<template>
<div>
  <div id="videoContainer"></div>
</div>
</template>

<style scoped>
#videoContainer{
  width: 100vw;
  height: 100vh;
}
</style>
