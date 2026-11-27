#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string_view>

namespace snowdesktop::runtime_modules
{
enum class Module : std::uint8_t { Taskbar, Tray, WindowMinimize, StartMenu, WallpaperPreview, Count };
inline constexpr std::size_t kCount = static_cast<std::size_t>(Module::Count);
inline constexpr std::array<std::string_view, kCount> kKeys{
    "taskbar", "tray", "windowMinimize", "startMenu", "wallpaperPreview"};
// Keep Explorer's taskbar (including its tray) and Wallpaper Engine under
// their own controllers in this build, even when importing an older policy.
inline constexpr std::array<bool, kCount> kAvailableInThisBuild{
    false, false, true, true, false};
constexpr bool AvailableInThisBuild(Module module) noexcept
{
    const auto index = static_cast<std::size_t>(module);
    return index < kCount && kAvailableInThisBuild[index];
}
struct Policy
{
    std::array<bool, kCount> allowed = kAvailableInThisBuild;
    bool Allows(Module module) const noexcept;
    bool operator==(const Policy&) const = default;
};

}
