# Wallpapers

Two packages cover the wallpaper sets:

- `deepin-wallpapers` 1.7.28-r1 installs the current official set (44 images)
  from linuxdeepin/deepin-wallpapers 1.7.28: the Deepin photo collection,
  the Unsplash set and the platform defaults, flattened into
  `/usr/share/wallpapers/deepin`.
- `deepin-wallpapers-classic` 1.0 installs the historical extras under
  `/usr/share/wallpapers/deepin-classic`, split by era:

| Directory | Source |
|---|---|
| `deepin15` | linuxdeepin/deepin-wallpapers tag `1.3` |
| `deepin20` | linuxdeepin/deepin-wallpapers tag `1.6.17` |
| `deepin23` | tag `1.7.7` (deepin, deepin-community, deepin-private) plus the `1.7.24` dark/light pair |
| `uos-home` | UOS Home `deepin-wallpapers` 1.8.4+home and `deepin-resources` 1.0.36+home |
| `uos` | `platform/uos` from 1.7.28, renamed with a `uos-` prefix |

Images whose SHA-256 matches an image in the current set are skipped, so the
classic package adds 58 new images (about 158 MB).

The UOS Home packages are not in the public GitHub repositories. They live
on the UOS Home apt repository, which requires a licensed machine's
authorization; the build-ready snapshot is published as the `1.0` release
asset of `Gentoo-deepinDE/deepin-wallpapers-classic`. No credentials are
stored in this overlay.
