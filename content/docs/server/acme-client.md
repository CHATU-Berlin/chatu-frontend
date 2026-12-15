---
title: ACME Client
weight: 2
---
# ACME Client

For each `--address` endpoint that uses **HTTPS** (`https://`), `chatu-server` automatically provisions and manages a TLS certificate via **ACME (Let’s Encrypt)**. The **entire certificate lifecycle** is handled (issuance, renewal, and replacement).

## Eligible addresses

- must specify the `https://` protocol schema
- must include a **public FQDN** that resolves to the server

Examples:

- `https://chatu.example.com`
- `https://chatu.example.com:8443`

Not eligible:

- `localhost:8080`
- `http://chatu.example.com`
