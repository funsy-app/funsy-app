# Funsy

Funsy plays funscripts on your Handy, Bluetooth toys and strokers in sync with your videos, on your desktop or in VR.

**Download it from the [latest release](https://github.com/funsy-app/funsy-app/releases/latest)**, or see the website: https://funsy-app.github.io/

For adults (18+).

## NixOS

The flake here packages the Linux download as it is, so nothing is compiled
(x86_64 and aarch64). In your flake's inputs:

```nix
funsy.url = "github:funsy-app/funsy-app";
funsy.inputs.nixpkgs.follows = "nixpkgs";
```

then, in your NixOS configuration:

```nix
imports = [ inputs.funsy.nixosModules.default ];
programs.funsy.enable = true;
```

which installs Funsy and lets you open a USB stroker's port without joining
`dialout`. Or only the package: `inputs.funsy.packages.${pkgs.system}.default`.
It follows the latest stable release.
