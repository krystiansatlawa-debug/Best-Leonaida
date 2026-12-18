# phone-kit base

Best-Leonaida uses the open-source phone-kit framework as the base for multi-app phone support.

Official source: https://github.com/dazacode/phone-kit
License: MIT or Apache-2.0

This directory contains integration notes only. The upstream framework is not copied or modified here.

## Required runtime

- GTA VI build 1.0.2.1
- VISE 0.5.2 or newer
- WebView2 Runtime
- phone-kit release installed in the VISE mods directory

## Integration boundary

The shared phone hub will use phone-kit's app registration, page navigation and input bridge. Individual mods remain separate and are connected through adapters.
