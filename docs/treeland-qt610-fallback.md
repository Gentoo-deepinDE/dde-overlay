Qt 6.10 fallback series for the next Treeland sync
==================================================

Upstream Treeland/Fedora has moved to Qt 6.11+ for the Vulkan renderer.
The fallback keeps Qt 6.10 usable by checking the Qt version at configure
time and selecting one of two paths: Vulkan when Qt >= 6.11, GLES2/pixman
when Qt < 6.11.

Patches against current upstream master (verified with git apply --check):

1. ../dde-base/treeland/files/08-disable-vulkan-on-qt610.patch
   Still applies unchanged. waylib/src/server/CMakeLists.txt now sets
   WLR_HAVE_VULKAN_RENDERER=0 and skips find_package(Vulkan) when
   Qt6_VERSION < 6.11 instead of failing with FATAL_ERROR.

2. ../dde-base/treeland/files/28-qt610-wlr-all-vulkan-header.patch
   Rebased version of ../09-build-without-vulkan-renderer.patch. Upstream
   moved WRenderHelper::renderFormats() outside ENABLE_VULKAN_RENDER, so the
   only remaining hunk includes <wlr/render/vulkan.h> unconditionally in
   wlr_all.h: wlr_renderer_is_vk() and Vulkan buffer helpers are used outside
   the guard, and dde-wlroots installs the header in every configuration.

3. ../dde-base/treeland/files/29-qt610-damage-visual-guard.patch
   The new Treeland debug channel calls WOutputRenderWindow damage-visual
   helpers that only exist in the Qt 6.12 Waylib. Guard them with QT_VERSION
   so newer Treeland still builds against the Qt 6.10 Waylib; the debug
   feature simply reports unavailable below Qt 6.12.

4. ../dde-base/treeland/files/04-guard-vulkan-header.patch is obsolete on current upstream:
   qwlrootsintegration.h already guards <qpa/qplatformvulkaninstance.h> with
   #ifdef ENABLE_VULKAN_RENDER.

Chroot validation (Ubuntu 26.04, Qt 6.10.2)
--------------------------------------------
- configure succeeded with 08 applied: the Vulkan renderer is disabled
  automatically and Qt 6.10 selects GLES2/pixman.
- Wrapping only the five files that contain the hard Qt 6.12 #error is NOT
  enough: sibling scenegraph files (wsgbatchrenderer.cpp, wsgdamage.cpp, ...)
  depend on the new Qt 6.12 private interfaces.
- A full build succeeded on Qt 6.10.2 with the previous Qt 6.10 Waylib module
  (from 0.12.5-r2) combined with the current Treeland sources and patch 11.
  This is the reliable fallback: select the Qt 6.10 Waylib module as a whole
  rather than trying to mix individual files.

Packaging recommendation: Qt 6.10 distributions (Ubuntu 26.04) stay on the
last Qt 6.10-compatible Treeland/Waylib snapshot (0.12.5-r2); Qt 6.12+
releases follow upstream. If a newer Treeland is required on Qt 6.10, build
it against the 0.12.5-r2 Waylib with patch 11.
