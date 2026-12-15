---
title: Client
description: Build the Flutter client application.
tags:
  - Nix
  - Flutter
  - Client
  - Linux
  - Web
weight: 1
---
# Client

The Flutter client application can be built for [Linux](#linux) and [Web](#web).
Both the [Linux](#linux) and [Web](#web) builds support pure Nix builds with guaranteed reproduciblity.

## Linux

To build a Linux desktop application, run the following command.

```
$ nix build .#client-linux
$ ls -l ./result/bin/chatu 
-r-xr-xr-x 1 root root 2023 Jan  1  1970 ./result/bin/chatu
```

## Web

To build a the static assets for a Web application, run the following command.

```
$ nix build .#client-web
$ ls -l ./result/
dr-xr-xr-x 6 root root    4096 Jan  1  1970 assets
dr-xr-xr-x 3 root root    4096 Jan  1  1970 canvaskit
-r--r--r-- 1 root root    1258 Jan  1  1970 favicon.png
-r--r--r-- 1 root root    8861 Jan  1  1970 flutter_bootstrap.js
-r--r--r-- 1 root root    2979 Jan  1  1970 flutter_bootstrap.js.br
-r--r--r-- 1 root root    3409 Jan  1  1970 flutter_bootstrap.js.gz
-r--r--r-- 1 root root    8535 Jan  1  1970 flutter.js
-r--r--r-- 1 root root    2853 Jan  1  1970 flutter.js.br
-r--r--r-- 1 root root    3268 Jan  1  1970 flutter.js.gz
-r--r--r-- 1 root root    8206 Jan  1  1970 flutter_service_worker.js
-r--r--r-- 1 root root    2384 Jan  1  1970 flutter_service_worker.js.br
-r--r--r-- 1 root root    2904 Jan  1  1970 flutter_service_worker.js.gz
dr-xr-xr-x 2 root root    4096 Jan  1  1970 icons
-r--r--r-- 1 root root    1191 Jan  1  1970 index.html
-r--r--r-- 1 root root     444 Jan  1  1970 index.html.br
-r--r--r-- 1 root root     636 Jan  1  1970 index.html.gz
-r--r--r-- 1 root root 3656731 Jan  1  1970 main.dart.js
-r--r--r-- 1 root root  789364 Jan  1  1970 main.dart.js.br
-r--r--r-- 1 root root 1051061 Jan  1  1970 main.dart.js.gz
-r--r--r-- 1 root root     905 Jan  1  1970 manifest.json
-r--r--r-- 1 root root      80 Jan  1  1970 version.json
```
