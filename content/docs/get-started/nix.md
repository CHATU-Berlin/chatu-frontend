---
title: Nix
description: Get up and running with Nix.
tags:
  - Nix
weight: 1
---
# Nix

Get up and running with Nix.

## Installation and Configuration

Install the package manager Nix as a [Linux Multi-User Installation](https://nixos.org/download/#nix-install-linux).
Enable the experimental features `nix-command` and `flakes` in the local Nix configuration.

```
$ mkdir -p ~/.config/nix
$ echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

Investigate the available packages by running the following command from the project's directory.

```
$ nix flake show
git+file:///home/user/gitlab.com/3antworten/chatu
├───devShells
│   └───x86_64-linux
│       └───default: development environment 'nix-shell'
├───formatter
│   └───x86_64-linux: package 'nixfmt-unstable-2025-04-04'
└───packages
    └───x86_64-linux
        ├───client-linux: package 'chatu-0.0.1'
        ├───client-web: package 'chatu-0.0.1'
        ├───docs: package 'docs'
        ├───server-bin: package 'chatu-server'
        └───server-systemd: package 'chatu-server.service'
```

### Development Shell

The Nix Flake offers a development shell with all necessary components pre-installed for local development.

```
$ nix develop
```
