# GitPilot / 码盒

Godot 4.x 图形化 Git 客户端。当前为阶段 1：项目骨架、主题、仓库列表页和本地仓库入口。

## 环境
- Godot 4.3 或更高版本（建议 Godot 4.4/4.5 稳定版）
- 桌面：直接导入 `project.godot` 并运行
- Android：安装 Android Build Template，配置 Android SDK/JDK 后导出 APK
- iOS：需要 macOS、Xcode 和 Godot iOS 导出模板

## 运行
1. 克隆或下载本仓库。
2. 使用 Godot 导入根目录的 `project.godot`。
3. 点击运行。

## 阶段 1 已实现
- 竖屏优先布局、深色/亮色主题切换
- 仓库列表、空状态、仓库卡片
- 添加本地仓库路径
- 桌面端选择本地目录
- 校验目录是否包含 `.git` 文件或目录
- 最近打开仓库列表保存在 `user://repositories.json`

## 当前限制
- 本阶段尚未集成 libgit2，仓库状态/分支/提交数据暂不读取。
- Android/iOS 的系统文件选择器需要后续原生 SAF/UIDocumentPicker 插件；当前路径输入可用于可访问路径，桌面端可使用目录选择器。
- GitHub PAT、SSH 私钥和密码不会在本阶段保存；后续必须接入系统安全存储。
- 不要把 Token 或私钥写入配置文件、日志或仓库。

## 后续阶段
2. GitHub PAT 登录、克隆、创建仓库
3. 工作区变更、diff、暂存、提交
4. 分支、远程、推送/拉取、冲突提示
5. SSH、安全存储、工作流与仪表盘
6. Android/桌面打包和测试
