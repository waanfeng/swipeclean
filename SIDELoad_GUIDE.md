# 无 Mac 安装 SwipeClean 到 iPhone（完全免费）

核心思路：用 GitHub 的**免费云 Mac** 编译出未签名的 IPA，再用 Windows 上的 **Sideloadly** 以你的 Apple ID 签名并安装。全程不需要买 Mac、不需要租服务器、不需要付费开发者账号。

---

## 第一步：注册 GitHub 并上传工程

1. 打开 https://github.com，用邮箱免费注册一个账号。
2. 点右上角 **+** → **New repository**。
3. 仓库名填 `swipeclean`，其他保持默认，点 **Create repository**。
4. 在这个仓库页面点 **uploading an existing file**（或 "Add file" → "Upload files"）。
5. 把 `SwipeClean` 文件夹里的**全部文件和子文件夹**都拖进去，包括：
   - `.github/workflows/build.yml`（隐藏文件夹，一定要带上）
   - `SwipeClean.xcodeproj`
   - `SwipeClean/` 整个源码文件夹
   - `README.md`、`SIDELoad_GUIDE.md`
6. 滚动到底部点 **Commit changes**。

> 如果你不熟悉网页上传，也可以下载 GitHub Desktop 把整个文件夹拖进去点 Publish。

---

## 第二步：在 GitHub 云 Mac 上编译

1. 上传完成后，点仓库顶部的 **Actions** 标签。
2. 左侧会出现一个叫 **Build SwipeClean IPA** 的工作流，点它。
3. 右侧点 **Run workflow** → 绿色按钮 **Run workflow**。
4. 等 3–8 分钟（首次可能更久），刷新页面，任务完成后会出现一个 **Artifacts** 区域。
5. 点 **SwipeClean-unsigned-ipa** 下载，得到一个 ZIP。
6. 解压 ZIP，里面就是 `SwipeClean.ipa`。

如果任务失败：点进红色那一步看日志，把报错发给我。

---

## 第三步：在 Windows 上用 Sideloadly 签名并安装

1. 下载 Sideloadly：https://sideloadly.io（选 Windows 版，免费）
2. 同时确保你的电脑装了 **iTunes**（Sideloadly 依赖它的驱动；微软商店版或官网版都行）
3. 用数据线把 iPhone 连到电脑，手机上弹“信任此电脑”点 **信任**，输入锁屏密码
4. 打开 Sideloadly，界面里：
   - **IPA** 那一栏点小文件夹图标，选刚才下载的 `SwipeClean.ipa`
   - **Apple ID** 填你的 Apple ID 邮箱
   - **Password** 填**App 专用密码**（不是你的 Apple ID 登录密码）
5. 如何获取 App 专用密码：
   - 浏览器打开 https://appleid.apple.com 登录
   - 在「登录与安全」→「App 专用密码」→ 点 **+** 生成一个新的
   - 复制那串密码（格式类似 `abcd-efgh-ijkl-mnop`），填进 Sideloadly
6. 点 **Start**，等待 1–3 分钟。过程中可能弹 iCloud 验证码，按手机提示输入即可。
7. 完成后 iPhone 上会出现 SwipeClean 图标。

---

## 第四步：在 iPhone 上信任并授权

1. 首次打开会提示“不受信任的企业级开发者”。去：
   `设置 → 通用 → VPN 与设备管理`（老系统叫“描述文件与设备管理”）
2. 点你的 Apple ID 名字 → 点 **信任**
3. 回到桌面重新打开 SwipeClean
4. 系统询问照片权限时，**务必选「所有照片」**（选“有限访问”会导致删除失败）
5. 开始滑动使用：上滑删除、下滑收藏、左右切换

---

## 重要提醒

- **7 天过期**：免费 Apple ID 签的应用 7 天后打不开。到时候数据线连上电脑，重新打开 Sideloadly，再点一次 **Start** 即可续期，App 数据不会丢。
- **保持网络**：签名时需要联网，安装完可以离线用。
- **隐私**：Sideloadly 只在你本地电脑上运行，Apple ID 密码只用于向苹果服务器申请签名，不经过第三方。
- **为什么不能直接发 IPA 给你**：每个 IPA 必须用签名者的 Apple ID 签，且签名时要做设备绑定。我没法用你的账号替你签，也没法绕过这个机制。

---

## 常见问题

| 问题 | 解决 |
| --- | --- |
| GitHub Actions 报错 | 把红色的日志截图发我 |
| Sideloadly 报 `invalid certificate` | 确认填的是 App 专用密码，不是登录密码 |
| 手机上找不到信任选项 | 先确认 App 确实装上了；重启手机再看 |
| 打开 App 闪退 | 去 `设置 → 隐私与安全性 → 开发者模式` 打开并重启 |
| 删除照片失败 | 去 `设置 → 照片` 把权限改成「所有照片」 |
