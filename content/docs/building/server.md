---
title: Server
description: Build production-grade server artifacts.
tags:
  - Nix
  - Server
  - Linux
  - Binary
  - Systemd
weight: 2
---
# Server

A server [binary](#binary) and [systemd](#systemd) unit complementing the Flutter app can be built.

## Binary

To build a standalone binary of the server, run the following command.

```
$ nix build .#server-bin
$ ls -l ./result/bin/chatu-server
-r-xr-xr-x 1 root root 7846000 Jan  1  1970 ./result/bin/chatu-server
```

## Systemd

To build a systemd unit of the server, run the following command.

```
$ nix build .#server-systemd
$ ls -l ./result
lrwxrwxrwx 1 user user 64 Jan 15 19:40 ./result -> /nix/store/vq2y6s2na0bslcynaqa4vkba0az9d74x-chatu-server.service
```

### Specifying `addresses`

To specify the desired address on which the server should listen to and therefore potentially also enable TLS provision via ACME, one can use a override of `addresses`.

```
$ nix build \
    --impure \
    --expr '(builtins.getFlake (toString ./.)).outputs.packages.x86_64-linux.server-systemd.override {
      addresses = ["http://chatu.example.com" "https://chatu.example.com"];
    }'
$ ls -l ./result
lrwxrwxrwx 1 user user 64 Jan 15 19:41 ./result -> /nix/store/6irjxvsjzm09hlbrmr17k08i0cl22ba9-chatu-server.service
```

### Setting Up as a Systemd Unit

The previously built Systemd unit can be installed like this.

```
$ cat ./result > /etc/systemd/system/chatu-server.service
$ systemctl enable chatu-server
$ systemctl start chatu-server
```

A restart of an updated version would then look like this

```
$ cat ./result > /etc/systemd/system/chatu-server.service
$ systemctl daemon-reload
$ systemctl restart chatu-server
```
