# GitPilot / 码盒

Godot 4.8 stable 图形化 Git 客户端，当前处于阶段 1 原型迭代。

## 环境与运行
- 使用 Godot 4.8 stable 导入根目录的 `project.godot`。
- 桌面端点击运行即可启动。
- Android 导出需安装 Godot Android Build Template，并配置 Android SDK/JDK。

## 当前界面能力
- 手机竖屏优先的首页与仓库列表。
- 深色/亮色主题切换，主题偏好保存在本机。
- 字体缩放设置。
- 本地仓库路径登记与移除（移除列表不会删除磁盘文件）。
- 应用内目录浏览器；Android 共享存储访问仍受系统 SAF 授权限制。
- GitHub PAT 身份验证：通过 GitHub `GET /user` 验证账号。Token 仅保存在当前进程内存，关闭应用后丢失，不会写入配置文件。

## 安全说明
- 不要将 PAT、SSH 私钥或密码提交到仓库。
- 当前尚未接入 Android Keystore / iOS Keychain / 桌面系统密钥链。
- GitHub 连接目前只验证身份，不会执行仓库创建、克隆、推送等操作。
- 不要在不可信设备上输入有写权限的 Token；建议使用最小权限 Token。

## 已知限制
- 尚未集成 libgit2，仓库分支、工作区状态、diff、提交等功能将在后续阶段实现。
- Android 共享存储目录需要 SAF 原生授权桥接；当前应用内浏览器无法绕过 Android Scoped Storage。
- iOS 文件访问需要 UIDocumentPicker 原生桥接。
- 目前尚未提供正式发布 APK；需要在 Godot 4.8 中完成导出和设备测试。

## 计划阶段
1. 项目骨架、主题、仓库列表、本地仓库入口。
2. GitHub 多账号安全存储、克隆与创建仓库。
3. 工作区变更、diff、暂存与提交。
4. 分支、远程、推送/拉取与冲突提示。
5. SSH、安全存储、工作流与仪表盘。
6. Android/桌面打包与测试。
