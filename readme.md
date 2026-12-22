# Venture VR Nix Flake

Unofficial Nix flake for [Venture](https://github.com/Villagers654/Venture), a Meta Quest emulator.
Packages the official v0.3.1 Linux release (x86_64 and aarch64).

## How to run

Assuming you have flakes enabled, all you need to do is enter:

```sh
nix run github:Soul327/venture-nix-flake
```

Alternative way to run without this project

```sh
nix-shell -p appimage-run --run   "appimage-run ./Venture-0.3.1-linux-x86_64.appimage"
```

## Known Requirements

- NixOS
- Flakes
- A Wayland session
- An OpenXR runtime (WiVRn, Monado or SteamVR)