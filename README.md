# SwipeClean — iPhone 相册滑动管理

一个用 SwiftUI + PhotoKit 写的原生 iOS App，直接读取系统相册，通过手势快速整理照片。

## 手势

| 手势 | 动作 |
| --- | --- |
| 上滑 | 删除照片（弹窗二次确认，移到「最近删除」，30 天内可恢复） |
| 下滑 | 收藏 / 取消收藏（写入系统「个人收藏」） |
| 左滑 | 下一张 |
| 右滑 | 上一张 |

界面底部也提供了同样的按钮，方便精确操作。

## 运行环境

- macOS + Xcode 15 或更高版本
- iPhone / iPad，iOS 16 或更高版本
- 一个 Apple ID（免费账号即可把 App 装到真机，7 天后需重新签名安装）

> 重要：Windows / Linux 无法直接编译和签名 iOS App。如果你没有 Mac，请按 **`SIDELoad_GUIDE.md`** 走「GitHub 云编译 + Sideloadly 签名」的免费方案，全程不需要买 Mac。也可以先用 `web-demo/index.html` 体验手势，但它不能真正删除系统相册里的照片。

## 安装到 iPhone（在 Mac 上操作）

> 前提：一台 Mac（macOS 13+）、Xcode 15+（Mac App Store 免费下载）、你的 Apple ID、iPhone（iOS 16+）和数据线。

1. 把 `SwipeClean.zip` 传到 Mac（隔空投送 / 微信 / 网盘 / U 盘都行），双击解压。
2. 打开解压后的 `SwipeClean` 文件夹，双击 `SwipeClean.xcodeproj`。首次打开 Xcode 会索引项目，等 1–2 分钟。若弹出 “Update to recommended settings”，点 **Update**。
3. 在 iPhone 上先做两件事：
   - 用数据线连上 Mac，手机上弹 “信任此电脑？” 点 **信任**，并输入锁屏密码。
   - 进入 `设置 > 隐私与安全性 > 开发者模式`，打开 **开发者模式** 并重启手机（iOS 16 必须做，否则 App 会闪退）。
4. 回到 Xcode：左侧导航器选蓝色项目 `SwipeClean` → 中间 `TARGETS` → `SwipeClean` → 顶部 `Signing & Capabilities`。
5. 勾选 **Automatically manage signing**；`Team` 选你的 Apple ID（第一次点 Add Account 登录，需通过两步验证）。
6. 若 `Bundle Identifier` 报红说已被占用，改成你自己的唯一标识，例如 `com.zhang.SwipeClean`（英文、反向域名写法，不要用中文）。
7. Xcode 窗口左上角运行按钮旁边，把设备从 “Any iOS Simulator” 改成你的 iPhone 名称。
8. 按 `Command + R` 或点 ▶️。等编译完成（首次约 1–3 分钟），App 会自动装到手机并打开。
9. 如果手机提示“不受信任的企业级开发者”：到 `设置 > 通用 > VPN与设备管理`（旧系统叫“描述文件与设备管理”）→ 点你的 Apple ID → **信任**。然后重新打开 App。
10. 系统询问照片权限时，**一定选「所有照片」**。选「有限访问」会导致删除失败。
11. 完成。免费 Apple ID 签名的 App 7 天后过期，到时候用数据线连上 Mac 再按 `Command + R` 运行一次即可续期。

## 文件说明

- `SwipeClean/SwipeCleanApp.swift` — App 入口
- `SwipeClean/ContentView.swift` — 权限状态与错误提示
- `SwipeClean/PhotoLibrary.swift` — 相册读取、收藏、删除、变化监听
- `SwipeClean/SwipeCleanView.swift` — 全屏照片与滑动手势
- `SwipeClean/Info.plist` — 相册权限描述
- `SwipeClean.xcodeproj/project.pbxproj` — Xcode 工程配置

## 隐私与安全

- 所有照片处理都在设备本地完成，不上传任何数据，无网络请求。
- 删除不是永久抹除，而是进入「最近删除」，可在系统相册中恢复。
- 如需永久删除，请到系统相册的「最近删除」中手动清空。

## 常见问题

- **提示“删除失败”**：到 `设置 > 照片` 把权限改成「所有照片」。
- **免费 Apple ID 装的应用 7 天后打不开**：这是 Apple 的限制，重新用 Xcode 运行一次即可续期；长期分发需要加入 Apple Developer Program 或使用 TestFlight。
- **滑动没反应**：滑动距离需要超过约 90 点；也可以直接用底部按钮。
