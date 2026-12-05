<p align="center"><img src="docs/images/icon.png" width="128" alt="CCGrid+"></p>

# CCGrid+

<p align="center">
  <a href="https://mellamocarl.github.io/repo/add/sileo/"><img src="https://img.shields.io/badge/Add_to-Sileo-2F80ED?style=for-the-badge" alt="Add to Sileo"></a>
  <a href="https://mellamocarl.github.io/repo/add/zebra/"><img src="https://img.shields.io/badge/Add_to-Zebra-8E44AD?style=for-the-badge" alt="Add to Zebra"></a>
  <a href="https://mellamocarl.github.io/repo/add/cydia/"><img src="https://img.shields.io/badge/Add_to-Cydia-A0522D?style=for-the-badge" alt="Add to Cydia"></a>
</p>

Expands the iPad Control Center grid with more columns and rows, keeping a separate layout from stock iPadOS.

<p align="center">
  <img src="docs/images/cc-landscape.png" width="640" alt="Control Center with an 11×10 grid in landscape">
</p>
<p align="center">
  <img src="docs/images/cc-portrait.png" width="300" alt="Control Center with an 11×10 grid in portrait">
  <img src="docs/images/edit-landscape.png" width="420" alt="Editing the larger grid">
</p>
<p align="center">
  <img src="docs/images/settings.png" width="520" alt="CCGrid+ settings">
</p>

## Features

- **Bigger grid**: as many columns and rows as fit your iPad (stock iPadOS is 4×8). CCGrid+ measures the Control Center on each device, so an 11" iPad Pro gets up to 11 columns and 10 rows, and larger iPads get more.
- **Stock look**: modules keep their original size and spacing; the grid simply grows.
- **Modules stay put**: added columns appear on the left and added rows at the bottom, so your modules keep their place against the right edge and the new cells stay empty. If you shrink the grid, modules that no longer fit are moved to free cells.
- **Separate layout**: while CCGrid+ is enabled, the Control Center uses its own saved layout. Your stock 4×8 layout is never touched, so it is still there when you boot without the jailbreak or disable the tweak.
- **Works with [CCSupport](https://github.com/opa334/CCSupport)** and its third-party modules (not required).
- **Respring without the passcode**: the Respring button in Settings keeps the device unlocked and brings you back to the CCGrid+ page.

## Usage

Open **Settings → CCGrid+**, pick the columns and rows, and tap **Respring**. Then edit the Control Center as usual (long-press an empty area) to fill the new cells.

## Installation

Add my repo to Sileo, Zebra or Cydia on your iPhone, iPad or iPod touch and install **CCGrid+**:

```
https://mellamocarl.github.io/repo/
```

You can also download the `.deb` from [Releases](https://github.com/MeLlamoCarl/CCGridPlus/releases): `iphoneos-arm64` for rootless, `iphoneos-arm` for rootful.

## Requirements

- iPad on iPadOS 18 or later (it does nothing on iPhone).
- Rootless or rootful jailbreak. Tested on an iPad Pro 11" with iPadOS 18.6 and Dopamine (rootless); the rootful build has not been tested on a device.

## Building

Requires [Theos](https://theos.dev).

```bash
make package FINALPACKAGE=1            # rootless (iphoneos-arm64)
make package FINALPACKAGE=1 ROOTFUL=1  # rootful (iphoneos-arm)
```

## Contact

- X: [@mellamocarl69](https://x.com/mellamocarl69)
- GitHub: [MeLlamoCarl](https://github.com/MeLlamoCarl)

## License

[MIT](LICENSE). © MeLlamoCarl.
