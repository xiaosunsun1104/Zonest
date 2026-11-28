#pragma once

namespace snowdesktop
{
[[nodiscard]] const wchar_t* ApplicationDisplayName() noexcept;
[[nodiscard]] const char* ApplicationVersion() noexcept;
[[nodiscard]] const wchar_t* ApplicationVersionWide() noexcept;
[[nodiscard]] const char* WidgetCompatibilityVersion() noexcept;
}
