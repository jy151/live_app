import AliRtcEngine from 'aliyun-rtc-sdk'

export function exposeSupportToWindow() {
  if (typeof window === 'undefined') return

  window.isSupported = async () => {
    const result = await AliRtcEngine.isSupported()
    return Boolean(result.support)
  }
}


