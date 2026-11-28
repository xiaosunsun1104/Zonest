# Fixed upstream input, offline and byte-verified. Keep upstream amalgamations
# unchanged; reproducibly adapt MSVC narrowing and Windows CPU accounting below.
set(SNOWDESKTOP_PERFETTO_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/third_party/perfetto")
file(SHA256 "${SNOWDESKTOP_PERFETTO_ROOT}/perfetto.h" SNOWDESKTOP_PERFETTO_HEADER_SHA256)
file(SHA256 "${SNOWDESKTOP_PERFETTO_ROOT}/perfetto.cc" SNOWDESKTOP_PERFETTO_SOURCE_SHA256)
if(NOT SNOWDESKTOP_PERFETTO_HEADER_SHA256 STREQUAL "df97880d56c765a4c51ffe7fd2c71ce4fbb3164677d81185e8488c1516e87470" OR
   NOT SNOWDESKTOP_PERFETTO_SOURCE_SHA256 STREQUAL "cfd4d552272f37da310d43c96c418788567d12174017e2fce061797297391e4c")
    message(FATAL_ERROR "Perfetto v58.2 SDK source integrity check failed")
endif()

set(SNOWDESKTOP_PERFETTO_GENERATED_DIR "${CMAKE_BINARY_DIR}/generated/perfetto")
file(MAKE_DIRECTORY "${SNOWDESKTOP_PERFETTO_GENERATED_DIR}")
file(READ "${SNOWDESKTOP_PERFETTO_ROOT}/perfetto.h" SNOWDESKTOP_PERFETTO_COMPILER_HEADER)
# The disabled debug check type-checks its argument without evaluating it.
# Express that directly instead of using a loop with a constant predicate.
string(REPLACE [=[} while (false && (x))]=]
    [=[  if constexpr (false) { (void)static_cast<bool>(x); } \
  } while (0)]=]
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
# Keep each runtime check's single evaluation, including checks used to
# invalidate a constexpr caller. A local boolean avoids a literal branch.
string(REPLACE [=[if (PERFETTO_UNLIKELY(!(x))) {]=]
    [=[if (bool perfetto_internal_check_failed = static_cast<bool>(!(x)); \
        PERFETTO_UNLIKELY(perfetto_internal_check_failed)) {]=]
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
string(REPLACE [=[    if ((wire_type == ProtoWireType::kFixed32 && (size % 4) != 0) ||
        (wire_type == ProtoWireType::kFixed64 && (size % 8) != 0)) {
      *parse_error_ = true;
      curr_value_valid_ = false;
      return;
    }]=] [=[    if constexpr (wire_type != ProtoWireType::kVarInt) {
      constexpr size_t kWidth = wire_type == ProtoWireType::kFixed32 ? 4 : 8;
      if ((size % kWidth) != 0) {
        *parse_error_ = true;
        curr_value_valid_ = false;
        return;
      }
    }]=]
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
string(REPLACE "if (wire_type == ProtoWireType::kVarInt)" "if constexpr (wire_type == ProtoWireType::kVarInt)"
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
string(REPLACE "if (FIELD_ID < PROTOZERO_DECODER_INITIAL_STACK_CAPACITY)" "if constexpr (FIELD_ID < PROTOZERO_DECODER_INITIAL_STACK_CAPACITY)"
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
# Category traits are compile-time flags; event kinds and enablement remain
# runtime tests for dynamic categories.
string(REPLACE [=[    if (CatTraits::kIsDynamic &&
        type != protos::pbzero::TrackEvent::TYPE_SLICE_END &&
        type != protos::pbzero::TrackEvent::TYPE_COUNTER) {
      DynamicCategory dynamic_category =
          CatTraits::GetDynamicCategory(category);
      Category cat = Category::FromDynamicCategory(dynamic_category);
      cat.ForEachGroupMember([&](const char* member_name, size_t name_size) {
        event_ctx.event()->add_categories(member_name, name_size);
        return true;
      });
    }]=] [=[    if constexpr (CatTraits::kIsDynamic) {
      if (type != protos::pbzero::TrackEvent::TYPE_SLICE_END &&
          type != protos::pbzero::TrackEvent::TYPE_COUNTER) {
        DynamicCategory dynamic_category =
            CatTraits::GetDynamicCategory(category);
        Category cat = Category::FromDynamicCategory(dynamic_category);
        cat.ForEachGroupMember([&](const char* member_name, size_t name_size) {
          event_ctx.event()->add_categories(member_name, name_size);
          return true;
        });
      }
    }]=]
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
string(REPLACE [=[          if (CatTraits::kIsDynamic &&
              !IsDynamicCategoryEnabled(
                  &ctx, CatTraits::GetDynamicCategory(category))) {
            return;
          }]=] [=[          if constexpr (CatTraits::kIsDynamic) {
            if (!IsDynamicCategoryEnabled(
                    &ctx, CatTraits::GetDynamicCategory(category))) {
              return;
            }
          }]=]
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
string(REPLACE "if (CatTraits::kIsDynamic)" "if constexpr (CatTraits::kIsDynamic)"
    SNOWDESKTOP_PERFETTO_COMPILER_HEADER "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}")
file(CONFIGURE OUTPUT "${SNOWDESKTOP_PERFETTO_GENERATED_DIR}/perfetto.h"
    CONTENT "${SNOWDESKTOP_PERFETTO_COMPILER_HEADER}" @ONLY)

file(READ "${SNOWDESKTOP_PERFETTO_ROOT}/perfetto.cc" SNOWDESKTOP_PERFETTO_COMPILER_SOURCE)
set(SNOWDESKTOP_PERFETTO_INDEX_INPUT
    "size_t page_idx;\n  uint8_t chunk_idx;\n  std::tie(page_idx, chunk_idx) = shmem_abi_.GetPageAndChunkIndex(chunk);")
set(SNOWDESKTOP_PERFETTO_LENGTH_INPUT
    "const size_t size_field_len = static_cast<size_t>(*out - size_field_start);")
string(FIND "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}" "${SNOWDESKTOP_PERFETTO_INDEX_INPUT}" SNOWDESKTOP_PERFETTO_INDEX_POSITION)
string(FIND "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}" "${SNOWDESKTOP_PERFETTO_LENGTH_INPUT}" SNOWDESKTOP_PERFETTO_LENGTH_POSITION)
if(SNOWDESKTOP_PERFETTO_INDEX_POSITION LESS 0 OR SNOWDESKTOP_PERFETTO_LENGTH_POSITION LESS 0)
    message(FATAL_ERROR "Perfetto v58.2 compatibility inputs changed; review before updating")
endif()
# GetPageAndChunkIndex returns pair<size_t,size_t>, and GetChunkState accepts
# size_t for both indexes. Retain the actual index type instead of narrowing it.
string(REPLACE "${SNOWDESKTOP_PERFETTO_INDEX_INPUT}"
    "size_t page_idx;\n  size_t chunk_idx;\n  std::tie(page_idx, chunk_idx) = shmem_abi_.GetPageAndChunkIndex(chunk);"
    SNOWDESKTOP_PERFETTO_COMPILER_SOURCE "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}")
# AppendLenDelim writes a uint32_t length as a varint (at most five bytes).
# Express that bounded length in the uint32_t type returned by this function.
string(REPLACE "${SNOWDESKTOP_PERFETTO_LENGTH_INPUT}"
    "const auto size_field_len = static_cast<uint32_t>(*out - size_field_start);"
    SNOWDESKTOP_PERFETTO_COMPILER_SOURCE "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}")
# QueryThreadCycleTime is not an elapsed-time clock. Its TSC calibration also
# returns zero for the first 50ms, then jumps to the thread's lifetime total.
# Use the upstream Windows/Arm GetThreadTimes path on all Windows processors.
# Keep the original signed SDK clock and trace format; short scopes retain the
# OS accounting granularity, which the report documents explicitly.
set(SNOWDESKTOP_PERFETTO_CPU_INPUT
    "TimeNanos GetThreadCPUTimeNs() {\n#if PERFETTO_BUILDFLAG(PERFETTO_ARCH_CPU_ARM64)")
string(FIND "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}" "${SNOWDESKTOP_PERFETTO_CPU_INPUT}" SNOWDESKTOP_PERFETTO_CPU_POSITION)
if(SNOWDESKTOP_PERFETTO_CPU_POSITION LESS 0)
    message(FATAL_ERROR "Perfetto v58.2 Windows CPU clock input changed; review before updating")
endif()
string(REPLACE "${SNOWDESKTOP_PERFETTO_CPU_INPUT}"
    "TimeNanos GetThreadCPUTimeNs() {\n#if 1 // SnowDesktop: OS thread CPU accounting, no cycle-to-time conversion."
    SNOWDESKTOP_PERFETTO_COMPILER_SOURCE "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}")
string(REPLACE "double TSCTicksPerSecond() {" "[[maybe_unused]] double TSCTicksPerSecond() {"
    SNOWDESKTOP_PERFETTO_COMPILER_SOURCE "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}")
set(SNOWDESKTOP_PERFETTO_COMPILER_FILE "${SNOWDESKTOP_PERFETTO_GENERATED_DIR}/perfetto.cc")
set(SNOWDESKTOP_PERFETTO_EXISTING_SOURCE "")
if(EXISTS "${SNOWDESKTOP_PERFETTO_COMPILER_FILE}")
    file(READ "${SNOWDESKTOP_PERFETTO_COMPILER_FILE}" SNOWDESKTOP_PERFETTO_EXISTING_SOURCE)
endif()
if(NOT SNOWDESKTOP_PERFETTO_EXISTING_SOURCE STREQUAL SNOWDESKTOP_PERFETTO_COMPILER_SOURCE)
    file(WRITE "${SNOWDESKTOP_PERFETTO_COMPILER_FILE}" "${SNOWDESKTOP_PERFETTO_COMPILER_SOURCE}")
endif()

add_library(SnowDesktopPerfettoSdk STATIC "${SNOWDESKTOP_PERFETTO_COMPILER_FILE}")
target_include_directories(SnowDesktopPerfettoSdk PUBLIC "${SNOWDESKTOP_PERFETTO_ROOT}")
target_compile_features(SnowDesktopPerfettoSdk PUBLIC cxx_std_17)
target_compile_definitions(SnowDesktopPerfettoSdk PRIVATE WIN32_LEAN_AND_MEAN NOMINMAX)
target_link_libraries(SnowDesktopPerfettoSdk PUBLIC ws2_32)
add_library(SnowDesktopPerfetto STATIC
    src/diagnostics/perfetto_categories.cpp
    src/diagnostics/perfetto_session.cpp
    src/diagnostics/performance_trace.cpp
    src/diagnostics/performance_animation.cpp
    src/diagnostics/performance_compositor_clock.cpp)
target_include_directories(SnowDesktopPerfetto PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/src")
target_include_directories(SnowDesktopPerfetto BEFORE PRIVATE "${SNOWDESKTOP_PERFETTO_GENERATED_DIR}")
set_property(SOURCE src/diagnostics/performance_capture.cpp APPEND PROPERTY
    INCLUDE_DIRECTORIES "${SNOWDESKTOP_PERFETTO_GENERATED_DIR}")
target_compile_features(SnowDesktopPerfetto PUBLIC cxx_std_20)
target_link_libraries(SnowDesktopPerfetto PUBLIC SnowDesktopPerfettoSdk)
if(MSVC)
    set_property(TARGET SnowDesktopPerfettoSdk SnowDesktopPerfetto PROPERTY
        MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
    target_compile_options(SnowDesktopPerfettoSdk PRIVATE /bigobj /permissive- /EHsc /utf-8)
    target_compile_options(SnowDesktopPerfetto PRIVATE /W4 /permissive- /EHsc /utf-8)
    target_compile_definitions(SnowDesktopPerfetto PRIVATE WIN32_LEAN_AND_MEAN NOMINMAX)
endif()

# Actual translation units that emit probes. Only targets consuming these
# sources link the SDK; unrelated unit tests keep their existing dependencies.
set(SNOWDESKTOP_PERFETTO_PROBE_SOURCES
    src/app/features/app_taskbar_integration.cpp
    src/app/dock/app_dock_window_control.cpp
    src/app/dock/app_dock_window_tracking.cpp
    src/app/dock/app_floating_dock_render.cpp
    src/app/dock/app_floating_dock_window.cpp
    src/app/lifecycle/app_message_dispatch.cpp
    src/app/lifecycle/app_run.cpp
    src/app/lifecycle/app_timer_dispatch.cpp
    src/app/popup/app_floating_popup_window.cpp
    src/app/popup/app_popup_geometry.cpp
    src/app/popup/app_popup_lifecycle.cpp
    src/app/render/app_composition_animation_overlay.cpp
    src/app/render/app_icon_loader.cpp
    src/app/render/app_paint.cpp
    src/app/render/app_scene_render.cpp
    src/app/render/desktop_backdrop_compositor.cpp
    src/app/shell/app_desktop_reload.cpp
    src/app/shell/app_desktop_enumeration.cpp
    src/app/shell/app_shell_file_operation.cpp
    src/app/widgets/app_widget_composition.cpp
    src/diagnostics/performance_capture.cpp
    src/diagnostics/performance_control_pipe.cpp
    src/dock/dock_window_transition.cpp
    src/dock/dock_settings.cpp
    src/shell/shell_extension_catalogue.cpp
    src/shell/shell_extension_service.cpp
    src/system/panel/system_panel.cpp
    src/system/status_bar/status_bar.cpp
    src/system/status_bar/status_bar_input_method.cpp
    src/system/status_bar/status_bar_view.cpp
    src/widget/data/widget_audio_analysis_provider.cpp
    src/widget/data/widget_gpu_sampler.cpp
    src/widget/data/widget_system_data_provider.cpp
    src/widget/runtime/lua_runtime.cpp
    src/widget/runtime/widget_engine.cpp
    src/widget/view/widget_surface_renderer.cpp
    src/widget/view/widget_view_renderer.cpp
    src/widget/view/widget_gpu_timing.cpp
    src/widgets/lua_script.cpp
    src/widget/runtime/widget_lua_lifecycle.cpp
    src/widget/tasks/widget_task_broker.cpp
    src/widget/tasks/widget_filesystem_task_executor.cpp
    src/widget/tasks/widget_audio_output_task_executor.cpp
    src/widget/tasks/widget_clipboard_task_executor.cpp
    src/widget/tasks/widget_media_task_executor.cpp
    src/widget/tasks/widget_app_task_executor.cpp
    src/widget/tasks/widget_native_task_executor.cpp
    src/widget/tasks/widget_location_task_executor.cpp
    src/ui/render/ui_animation_scheduler.cpp
    src/widget/view/widget_view_lua.cpp
    src/winui/settings_window_host.cpp
)
