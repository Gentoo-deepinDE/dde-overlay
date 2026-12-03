# Maintainer: Felix Yan <felixonmars@archlinux.org>

pkgname=xdg-desktop-portal-dde
pkgver=6.2.2
pkgrel=1
pkgdesc='A backend implementation for xdg-desktop-portal on Deepin desktop environment'
arch=('x86_64')
url="https://github.com/linuxdeepin/xdg-desktop-portal-dde"
license=('LGPL-3.0-or-later')
depends=('dtk6core' 'dtk6declarative' 'dtk6widget' 'qt6-base' 'qt6-declarative' 'wayland'
         'glibc' 'libgcc' 'libstdc++' 'libdrm' 'libpipewire' 'mesa' 'xdg-desktop-portal')
makedepends=('git' 'cmake' 'ninja' 'python' 'qt6-tools'
             'treeland-protocols' 'wayland-protocols' 'wlr-protocols')
provides=(xdg-desktop-portal-impl)
groups=('deepin')
source=("git+https://github.com/linuxdeepin/xdg-desktop-portal-dde.git#tag=$pkgver")
sha512sums=('b93dedc6c0fbe590935ea53213a6c7e3f165ebd7101e64d2ee102f1d4876317c22c771c21ae9f978cf882186096ad6953cf9bcc784755e2b6fe1d3f0c472a146')

build() {
  cd xdg-desktop-portal-dde
  cmake . -GNinja -DCMAKE_INSTALL_LIBEXECDIR=lib
  ninja
}

check() {
  cd xdg-desktop-portal-dde
  ctest --output-on-failure
}

package() {
  cd xdg-desktop-portal-dde
  DESTDIR="$pkgdir" ninja install
}
