<p align="center"><img src="docs/images/icon.png" width="128" alt="CCGrid+"></p>

# CCGrid+

<p align="center">
  <a href="https://mellamocarl.github.io/repo/add/sileo/"><img src="https://img.shields.io/badge/Add_to-Sileo-2F80ED?style=for-the-badge" alt="Add to Sileo"></a>
  <a href="https://mellamocarl.github.io/repo/add/zebra/"><img src="https://img.shields.io/badge/Add_to-Zebra-8E44AD?style=for-the-badge" alt="Add to Zebra"></a>
  <a href="https://mellamocarl.github.io/repo/add/cydia/"><img src="https://img.shields.io/badge/Add_to-Cydia-A0522D?style=for-the-badge" alt="Add to Cydia"></a>
</p>

Expands the iPad Control Center grid with more columns and rows, keeping a separate layout from stock iOS.

## Installation

Add my repo to Sileo, Zebra or Cydia on your iPhone, iPad or iPod touch and install **CCGrid+**:

```
https://mellamocarl.github.io/repo/
```

You can also download the `.deb` from [Releases](https://github.com/MeLlamoCarl/CCGridPlus/releases): `iphoneos-arm64` for rootless, `iphoneos-arm` for rootful.

## Requirements

- iOS 15 or later.
- Rootless or rootful jailbreak.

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
