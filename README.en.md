# Zonest · 桌辑

[简体中文](README.md)

Zonest brings together code from open-source desktop organizers. Group apps and files into resizable desktop panels, and keep common shortcuts in a Dock that can appear when you hover at the screen edge.

## Download and run

The portable build targets **Windows 11 x64**. [Open the download page](https://github.com/xiaosunsun1104/Zonest/releases/latest)

1. Download `Zonest-portable-x64-*.zip` from the release's **Assets**.
2. Right-click the ZIP and choose **Extract All**.
3. Open the extracted folder and double-click **`SnowDesktop.exe`**. If Explorer hides file extensions, look for the **SnowDesktop** application.

Keep the executable alongside the runtime files from the ZIP. The release also provides `SHA256SUMS.txt` to verify the download.

## Preview and features

![Zonest sample desktop with an app collection, a mapped project folder, and a Dock](docs/images/desktop-overview.png)

The previews use the v1.0.0 interface with sample data.

- Right-click an empty spot on the desktop, choose Add component → Collection, then drag items into it. Drag the lower-right handle to resize it.
- Use a Folder Mapping to show an existing folder on the desktop while keeping its files in place.
- Pin apps and folders to the Dock. Enable edge reveal, select Hover, and enable showing the Dock only when summoned.
- Hide desktop app labels and tune the frosted glass on desktop groups. Windows and your wallpaper app retain control of the taskbar and wallpaper.

![Dock edge-hover settings](docs/images/dock-settings.png)

![Theme and material settings](docs/images/theme-settings.png)

## Build and test

Install Visual Studio 2022 with the Desktop development with C++ workload, the Windows SDK, and CMake 3.24 or newer. NuGet restores the pinned Windows App SDK and C++/WinRT packages.

```powershell
.\scripts\build.bat
.\scripts\test.bat full
pwsh -NoProfile -File .\scripts\package_release.ps1 -PortableOnly
```

The portable archive and checksum go in `artifacts/v1.0.0.0/github-portable/`.

## Credits and license

Zonest is based on SnowDesktop. The core is licensed under GNU GPL v3.0. The corresponding source is attached to each GitHub release. See [SnowDesktop](https://github.com/FreeFallingSnow/SnowDesktop), the [license](LICENSE), and the [third-party notices](THIRD_PARTY_NOTICES.md).
