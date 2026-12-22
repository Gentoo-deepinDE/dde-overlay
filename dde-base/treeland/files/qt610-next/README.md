Qt 6.10 fallback series for the next Treeland sync
==================================================

Upstream Treeland/Fedora has moved to Qt 6.11+ for the Vulkan renderer.
The fallback keeps Qt 6.10 usable by checking the Qt version at configure
time and selecting one of two paths: Vulkan when Qt >= 6.11, GLES2/pixman
when Qt < 6.11.

Patches against current upstream master (verified with git apply --check):

1. ../08-disable-vulkan-on-qt610.patch
   Still applies unchanged. waylib/src/server/CMakeLists.txt now sets
   WLR_HAVE_VULKAN_RENDERER=0 and skips find_package(Vulkan) when
   Qt6_VERSION < 6.11 instead of failing with FATAL_ERROR.

2. 09-wlr-all-vulkan-header.patch
   Rebased version of ../09-build-without-vulkan-renderer.patch. Upstream
   moved WRenderHelper::renderFormats() outside ENABLE_VULKAN_RENDER, so the
   only remaining hunk includes <wlr/render/vulkan.h> unconditionally in
   wlr_all.h: wlr_renderer_is_vk() and Vulkan buffer helpers are used outside
   the guard, and dde-wlroots installs the header in every configuration.

3. 10-restore-qt610-render-paths.patch
   Current upstream Waylib refuses to compile below Qt 6.12 in five files
   (wbufferrenderer.cpp, wrenderbuffernode.cpp, wsgbatchrenderer_p.h,
   woutputrenderwindow.cpp, wrenderhelper.cpp). The patch keeps both
   implementations selected by QT_VERSION: the current upstream code on
   Qt >= 6.12, and the last Qt 6.10-compatible code (from 0.12.5-r2) on
   older Qt. No hard #error remains.

4. ../04-guard-vulkan-header.patch is obsolete on current upstream:
   qwlrootsintegration.h already guards <qpa/qplatformvulkaninstance.h> with
   #ifdef ENABLE_VULKAN_RENDER.

Upstream also already has QT_VERSION branches for Qt 6.11/6.12 in
qwlrootsintegration.cpp and wqmlcreator.cpp. The remaining hard Qt 6.12
requirement is handled by 10-restore-qt610-render-paths.patch. A real Qt 6.10
build is still needed to validate the restored render paths.
