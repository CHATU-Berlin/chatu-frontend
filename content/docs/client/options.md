---
title: Options
weight: 7
---
# Options

The frontend provides query parameters to control the behaviour concerning [bots](#bot) and the [CORS proxy](#cors-proxy).

## Bot

The frontend can be started with a specific bot already pre-selected by specifying the `bot` query parameter, e.g. https://chatu.example.com/?bot=smalltalk.
Valid options for the query parameter involve

- `mentor`
- `mts`
- `sekretariat`
- `smalltalk`
- `studyprograms`

## CORS Proxy

The frontend can use an explicitly configured CORS proxy for web link previews.

- Set `proxy` to the URL of a service you operate, for example `?proxy=https://cors.example.com/proxy`.
- Leave `proxy` empty or omit it to fetch previews from their original sites. Sites that disallow cross-origin access may not provide a preview.
