---
title: Systemd
weight: 5
---
# Systemd

```
[Unit]
Description=Chatu Server
After=network.target

[Service]
ExecStart=/nix/store/x9mhf4833xzqmlvwn4vdbl64pkih9xy5-chatu-server/bin/chatu-server --path=/nix/store/5kjfyql8jhli887avxdkc0p5fymy0n8a-chatu-0.0.1 --address=localhost:8080
Restart=on-failure

[Install]
WantedBy=multi-user.target
```
