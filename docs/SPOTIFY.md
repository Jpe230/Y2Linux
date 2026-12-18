# Spotify preview on baseline 322

This branch pairs with [Y2Reborn spotify-preview](https://github.com/Jpe230/Y2Reborn/tree/spotify-preview).
It builds a fresh Y2Linux kernel and root filesystem with the player and its private
audio shim through Buildroot. The public package contains no Soloist engine, owner key,
SSH service or API credentials. Setup happens on the player after installation.

## Build a local candidate

Use the Linux x86-64 prerequisites and exact stock Y2 FM inputs in sections 1 and 3
of the [upstream build guide](BUILDING.md). Skip the SSH key step. Keep both repositories
in sibling directories named Y2Linux and Y2Reborn with clean working trees.
From this directory run the following command with your original unpacked stock files.

    tools/production/spotify-preview.sh /path/to/stock-firmware

The builder verifies the stock hashes before starting. The public build excludes
owner credentials. It validates the first-install package and checks privacy before
creating a local candidate ZIP and checksum under out. No device is accessed.

## Before release

The ZIP is untested. Never flash a first-install profile to preserve data. Verify
partition choices, recovery, legal information, matching source distribution, CE
compatibility, stock radio provisioning and persistence on real hardware. Follow
the [phone setup guide](https://jpe230.github.io/Y2Reborn/setup/) to test both pairing
modes and replacement of a verified Soloist build.

The preview channel points to this fork. The installed update trust list is intentionally
empty until a separate release key and recovery procedure are qualified. Do not publish
this preview as an OTA or use an upstream signing identity. Updating Soloist is independent
of the firmware and requires a reviewed archive.
