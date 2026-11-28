# 三人同行

使用提供的毕业合照制作的离线 iPhone 互动纪念 App。轻点三位人物查看寄语；“一起抛帽”触发动画并逐次解锁三张纪念卡；“未来寄语”轮换四句文案；解锁后可通过系统分享原照片。解锁进度仅保存在本机。

## 在 Mac 上导出 IPA

需要 Xcode（含 iOS SDK）、XcodeGen 和可用的 Apple 签名证书及 provisioning profile。运行 `./build_ipa.sh`；若没有开发者签名配置，先在 Xcode 的 Signing & Capabilities 中设置团队和唯一的 Bundle ID。脚本默认导出 development IPA；若需其他分发方式，修改 `build/ExportOptions.plist` 的 `method` 后重新执行导出步骤。

此工程在 Linux 环境下编写，未经过 Xcode 编译或 iPhone 15 实机验证。图片与角色对应区域以原图位置估算，可在 `ThreeOfUsApp.swift` 的 `friends` 中调整。
