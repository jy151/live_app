###################### 混淆配置 #########################
-keep class com.aliyun.im.common.** { *; }
-keepclassmembers class com.aliyun.im.common.** { *; }

-keep class com.aliyun.im.interaction.** { *; }
-keepclassmembers class com.aliyun.im.interaction.** { *; }

-keep interface com.aliyun.im.AliVCIMInterface { *; }
-keep interface com.aliyun.im.AliVCIMGroupInterface { *; }
-keep interface com.aliyun.im.AliVCIMMessageInterface { *; }
