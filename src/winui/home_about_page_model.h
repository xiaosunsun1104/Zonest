#pragma once

#include <cstdint>
#include <string_view>

namespace snowdesktop::winui
{

class DebugPageSession
{
public:
    void Unlock() noexcept { unlocked_ = true; }
    bool Visible(bool temporaryInitialization) noexcept
    {
        unlocked_ = unlocked_ || temporaryInitialization;
        return unlocked_;
    }
private:
    bool unlocked_ = false;
};

/** Third-party attribution links shown in About. */
enum class HomeAboutLink : std::uint8_t
{
    EverythingSdk,
    DearImGui,
    Lua,
    PinyinData,
    TranslucentTb,
    Yasb,
    MiSans, HarmonyOsSans,
};

[[nodiscard]] constexpr std::wstring_view HomeAboutLinkUri(
    HomeAboutLink link) noexcept
{
    switch (link)
    {
    case HomeAboutLink::EverythingSdk:
        return L"https://www.voidtools.com/support/everything/sdk/";
    case HomeAboutLink::DearImGui:
        return L"https://github.com/ocornut/imgui";
    case HomeAboutLink::Lua:
        return L"https://www.lua.org/";
    case HomeAboutLink::PinyinData:
        return L"https://github.com/mozillazg/pinyin-data";
    case HomeAboutLink::TranslucentTb:
        return L"https://github.com/TranslucentTB/TranslucentTB/tree/"
               L"322e2b7395a51975150126276308b415970e080b";
    case HomeAboutLink::MiSans: return L"https://hyperos.mi.com/font/zh/";
    case HomeAboutLink::HarmonyOsSans: return L"https://developer.huawei.com/consumer/cn/design/resource/";
    case HomeAboutLink::Yasb:
        return L"https://github.com/amnweb/yasb/tree/d6d1e6d553b0aac34fd5fb34928d3ca82b8d055f";
    }
    return {};
}

enum class HomeAboutCommand : std::uint8_t
{
    CheckForUpdates,
    // Value 1 belonged to the removed network-update cancellation.
    OpenLicense = 3,
    OpenThirdPartyNotices,
};

} // namespace snowdesktop::winui
