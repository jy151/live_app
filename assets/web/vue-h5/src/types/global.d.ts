export {}

declare global {
  interface Window {
    getCameraList: () => Promise<any>;
    startPreview: (data) => Promise<void>;
    isSupported?: () => Promise<boolean>
    aliRtcEngine?: any
    flutter_inappwebview?: any
    startLive?: (data: {
      appId?: string
      appKey?: string
      anchorId?: string
      userId?: string
      channelId?:string
      channelProfile?:string


    }) => Promise<void>
    destroySdk?: () => Promise<void>
    getRemoteUserList?:  ()=> any
    stopLive?: (data: {channelProfile:String}) => Promise<void>
    leaveLive?: () => Promise<void>
    enableBeauty?: () => Promise<void>
    switchCamera?: (data: {index:number}) => Promise<void>
    setBeauty?: (data: {whitening:number, smoothnessLevel:number}) => Promise<void>
    closeBeauty?: () => Promise<void>
    pushLive?: (data: {url:string}) => Promise<void>
    stopPush?: () => Promise<void>
    startPreview2?: () => Promise<void>

    setBeautyEffect(data: any): void;

  }
}


