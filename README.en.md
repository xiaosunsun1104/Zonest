# Zonest · 桌辑

[简体中文](README.md)

Zonest organizes your Windows desktop into resizable groups for apps and files. Its edge dock can stay hidden until you move the pointer to it.

## Download and run

Download `Zonest-portable-x64-*.zip` from this repository's **Releases**. Extract the entire archive, then run `SnowDesktop.exe`. The portable build targets Windows 11 x64. Use `SHA256SUMS.txt` on the same release to verify the download.

## Features

- Right-click an empty spot on the desktop, choose Add component → Collection, then drag items into it. Drag the lower-right handle to resize it.
- Use a Folder Mapping to show an existing folder on the desktop while keeping its files in place.
- Pin apps and folders to the Dock. Enable edge reveal, select Hover, and enable showing the Dock only when summoned.
- Hide desktop app labels and tune the frosted glass on desktop groups. Windows and your wallpaper app retain control of the taskbar and wallpaper.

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
