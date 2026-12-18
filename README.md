# Python编辑器（Android）

这是一个基于 Kivy + Python 3 的 Android Python 代码编辑器工程。

## 已实现
- Python 代码输入与本地执行
- `print()` 输出显示
- 异常与 Traceback 显示（含文件名和行号）
- 新建、打开、保存 `.py` 文件
- 中文界面、竖屏布局

## 生成 APK
当前交付环境没有可验证的 Android SDK/NDK 构建链，因此这里提供完整 Android 工程和自动构建配置，而不伪称已经生成 APK。

1. 将整个工程上传到一个 GitHub 仓库。
2. 打开仓库的 **Actions** 页面。
3. 选择 **Build Android APK**，点击 **Run workflow**。
4. 构建完成后，在该次运行页面的 **Artifacts** 中下载 `Python编辑器-Android-APK`，里面是 debug APK。

也可以在安装了 Buildozer、Android SDK/NDK 的 Linux 环境运行：
```bash
pip install buildozer cython==0.29.36
buildozer android debug
```
APK 会生成在 `bin/` 目录。

## 安全说明
编辑器会在应用进程内执行用户输入的 Python 代码。请只运行自己编写或信任的代码；此版本不是沙箱，不应运行来源不明的脚本。
