# 桌辑 · Zonest

[English](README.en.md)

桌辑是一款 Windows 桌面整理工具。它把常用应用和文件收进可拖动、可调整大小的分区，也能在屏幕边缘放一个按需展开的 Dock。

## 下载与启动

从本仓库的 **Releases** 下载 `Zonest-portable-x64-*.zip`。完整解压后运行 `SnowDesktop.exe`。便携版面向 Windows 11 x64，同页提供 `SHA256SUMS.txt` 供校验。

## 使用

- 右键桌面空白处，选择「添加组件」→「集合」，然后把常用项目拖进去。拖动右下角的小圆点可调整大小。
- 用「文件夹映射」把现有文件夹的内容显示在桌面上，文件保留原位置。
- 在 Dock 设置中开启「仅在唤起时显示」和屏幕边缘唤起，把唤起方式选为「悬停」。Dock 可固定应用和文件夹。
- 桌面软件图标支持隐藏名称，分区支持调整毛玻璃效果。Windows 任务栏和 Wallpaper Engine 的壁纸由各自的工具管理。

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
