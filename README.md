# 桌辑 · Zonest

[English](README.en.md)

桌辑集合了一部分开源桌面整理项目的代码，让你把常用软件和文件收进桌面分区，把常用入口留在屏幕边缘。分区可以拖动、缩放和调整毛玻璃效果，Dock 可以设成平时隐藏、鼠标移到边缘时展开。

## 下载与启动

桌辑面向 **Windows 11 x64**。[下载 EXE 安装包](https://github.com/xiaosunsun1104/Zonest/releases/download/v1.0.0/Zonest-1.0.0-Setup-x64.exe)

下载后双击 `Zonest-1.0.0-Setup-x64.exe`，按向导安装。安装完成后可以从开始菜单打开 **Zonest**，也可以在安装时勾选创建桌面快捷方式。

便携版可以完整解压后运行 `Zonest/Zonest.exe`。[下载便携 ZIP](https://github.com/xiaosunsun1104/Zonest/releases/download/v1.0.0/Zonest-1.0.0-Windows-x64.zip)

## 界面预览

![桌辑桌面示例，左侧是常用应用集合，右侧是项目资料文件夹映射，底部是 Dock](docs/images/desktop-overview.png)

截图使用 v1.0.0 的界面和示例数据。

### 桌面分区与文件夹映射

右键桌面空白处，选择「添加组件」→「集合」，把常用应用拖进分区。拖动右下角的小圆点可调整大小。用「文件夹映射」在桌面显示指定目录的内容，文件仍保留在原位置。

### 鼠标悬停唤起 Dock

在 Dock 设置中开启「仅在唤起时显示」和「屏幕边缘唤起」，把唤起方式选为「悬停」。应用和文件夹都可以固定到 Dock，位置和悬停延时可调。

![Dock 设置中的屏幕边缘悬停和延时选项](docs/images/dock-settings.png)

### 图标与毛玻璃

可以隐藏桌面软件图标的名称，调整分区的毛玻璃效果，也可以分别设置弹窗、快捷面板和 Dock 的主题。Windows 任务栏和 Wallpaper Engine 的壁纸由各自的工具管理。

![桌辑的主题与材质设置](docs/images/theme-settings.png)

## 构建与测试

需要 Visual Studio 2022 的「使用 C++ 的桌面开发」工作负载、Windows SDK、CMake 3.24 或更新版本。NuGet 会还原项目指定的 Windows App SDK 和 C++/WinRT 版本。

```powershell
.\scripts\build.bat
.\scripts\test.bat full
pwsh -NoProfile -File .\scripts\package_release.ps1 -PortableOnly
```

便携包和校验文件位于 `artifacts/v1.0.0.0/github-portable/`。

## 来源与许可

桌辑基于 SnowDesktop 改编，核心采用 GNU GPL v3.0。发布版本的源码可从同一 GitHub Release 的源码附件获取。上游项目、许可证和所用第三方组件见 [SnowDesktop](https://github.com/FreeFallingSnow/SnowDesktop)、[LICENSE](LICENSE) 和[第三方声明](THIRD_PARTY_NOTICES.md)。
