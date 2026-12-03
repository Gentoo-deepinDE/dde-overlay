# Maintainer: Felix Yan <felixonmars@archlinux.org>

pkgname=deepin-image-viewer
pkgver=6.1.6
pkgrel=1
pkgdesc='An image viewing tool with fashion interface and smooth performance'
arch=('x86_64')
url="https://github.com/linuxdeepin/deepin-image-viewer"
license=('GPL-3.0-or-later')
depends=('deepin-qt6integration' 'qt6-base' 'qt6-declarative' 'qt6-5compat'
         'qt6-imageformats' 'qt6-svg' 'dtk6core' 'dtk6gui' 'dtk6widget'
         'dtk6declarative' 'glibc' 'libgcc' 'libstdc++'
         'libgl' 'libraw' 'libexif' 'libtiff' 'libheif' 'zlib' 'hicolor-icon-theme' 'opencv')
makedepends=('git' 'cmake' 'ninja' 'qt6-tools')
optdepends=('deepin-manual: for help manual'
            'deepin-shortcut-viewer: for shortcut display'
            'kimageformats: support for additional image formats')
groups=('deepin')
source=("git+https://github.com/linuxdeepin/deepin-image-viewer.git#tag=$pkgver"
        "$pkgname-6.0.1-fix-missing-qt-includes.patch"
        "$pkgname-6.0.0-disable-ocr-plugin-manager.patch")
sha512sums=('ece312f808014bf448d7b44fda04d3c9832810e5fbe179367081df30a88540a8c5922c1b2cbffa4848b39b97b0c7fe8ae69078441819434379e4b580cd9a6367'
            'b327d66c0324be7f69d433e5a294f85917553a325161a1d19763b9e2c19af62b0c5c92d18d4d7982198fc33b1654a82e5e35a856660f8b11f9567af8b7208224'
            '817eff06aa0dfcc7ca2a74f3faf6aef13f41cb0172c05f7b263d8dbe6a65e5946824a4ce951703db11d08d42a12b3567c49535470b1263233a9169a777161de2')

prepare() {
  cd deepin-image-viewer
  # Fix missing Qt includes for QMimeData and QJson classes.
  git apply ../$pkgname-6.0.1-fix-missing-qt-includes.patch
  # deepin-ocr-plugin-manager is not packaged; use system OpenCV without live-text analysis.
  git apply ../$pkgname-6.0.0-disable-ocr-plugin-manager.patch
}

build() {
  cmake -B build -S deepin-image-viewer -GNinja \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
  ninja -C build
}

package() {
  DESTDIR="$pkgdir" ninja -C build install
}
