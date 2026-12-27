#!/usr/bin/env bash
for browser in google-chrome-stable google-chrome firefox chromium; do
    if command -v "$browser" >/dev/null 2>&1; then
        exec "$browser" "$@"
    fi
done
