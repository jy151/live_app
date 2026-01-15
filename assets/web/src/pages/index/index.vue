<script lang="ts" setup>
import AliRtcEngine from 'aliyun-rtc-sdk'

defineOptions({
  name: 'Home',
})
definePage({
  // 使用 type: "home" 属性设置首页，其他页面不需要设置，默认为page
  type: 'home',
  style: {
    // 'custom' 表示开启自定义导航栏，默认 'default'
    navigationStyle: 'custom',
    navigationBarTitleText: '开播预览',
  },
})

const state = {
}
let aliRtcEngine = null

onLoad(async (props) => {
  // 检测环境
  const params = props.params
  console.log('params', params)
  if (!params) {
    uni.showToast({ title: '参数为空' })
    return
  }

  /// url 解码
  const data = JSON.parse(params)
  console.log('data', data)
  try {
    const checkResult = await AliRtcEngine.isSupported()
    if (!checkResult.support) {
      await uni.showToast({
        title: '系统不支持',
      })
    }

    aliRtcEngine = AliRtcEngine.getInstance()

    aliRtcEngine.on('localDeviceException', (deviceType, exceptionType, message) => {
      console.log('本地设备异常:', deviceType, exceptionType, message)
    })

    /// 开启视频预览
    await aliRtcEngine.joinChannel({
      channelId: data.channelid,
      userId: data.userId.toString(),
      appId: data.appid,
      token: data.token,
      timestamp: data.timestamp,
    }, data.userName)
    // 获取摄像头列表
    const cameras = await AliRtcEngine.getCameraList()
    console.log('cameras', JSON.stringify(cameras))
    // 切换到第一个摄像头
    if (cameras.length > 0) {
      await aliRtcEngine.switchCamera(cameras[0].deviceId)
    }
    await aliRtcEngine.enableLocalVideo()

    const localPreviewer = document.getElementById('localPreviewer')
    console.log('localPreviewer', localPreviewer)
    if (!localPreviewer) {
      await uni.showToast({ title: '本地预览器不存在' })

      return
    }
    await aliRtcEngine.setLocalViewConfig(localPreviewer, 1)
    await aliRtcEngine.startPreview(1)
    console.log('开始预览 startPreview')
  }
  catch (e) {
    await uni.showToast({ title: '操作失败' })
    console.error('输出报错', e)
  }
})
</script>

<template>
  <view class="bg-[#0c0a12]">
    <div
      id="localPreviewer"
      muted
      style="display: block;width: 320px;height: 180px; "
    />
  </view>
</template>

<style lang="scss">
page {
  background: #0c0a12;
}
</style>
