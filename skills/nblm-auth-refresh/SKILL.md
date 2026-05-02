---
name: nblm-auth-refresh
description: Refresh nblm (NotebookLM) Google authentication by extracting cookies directly from macOS Chrome — no browser launch, no manual login needed. Use when: nblm returns auth errors, cookies expired, first-time setup, or user says "refresh nblm auth", "nblm 登录失效", "cookie 过期", "nblm 重新授权". Requires Chrome logged in to Google and pycookiecheat installed.
---

# nblm-auth-refresh

## Overview

Extracts Google cookies from the running Chrome browser (macOS Keychain decryption via `pycookiecheat`) and writes them directly to nblm's auth file in Playwright storage_state format.

No browser launch. No manual interaction required.

## Auth file location

```
~/.openclaw/workspace/skills/nblm/data/auth/google.json
```

## Quick usage

```bash
# Refresh (default — run when auth fails or cookies are stale)
/opt/homebrew/bin/python3.13 ~/.agents/skills/nblm-auth-refresh/scripts/refresh_nblm_auth.py

# Check auth age only
/opt/homebrew/bin/python3.13 ~/.agents/skills/nblm-auth-refresh/scripts/refresh_nblm_auth.py --check
```

## Prerequisites

- macOS with Chrome installed and logged in to Google
- `pycookiecheat` installed:
  ```bash
  /opt/homebrew/bin/python3.13 -m pip install pycookiecheat --break-system-packages
  ```

## When to refresh

- nblm returns 401/auth errors
- `--check` shows age > 10 days
- After logging out and back in to Google in Chrome
- After a long period of inactivity

## Workflow

1. Run `refresh_nblm_auth.py`
2. Script extracts ~20 Google cookies from Chrome's SQLite DB (auto-decrypts via macOS Keychain)
3. Writes Playwright-compatible `storage_state.json` to auth file
4. Verify with: `python3 scripts/run.py nblm_cli.py notebooks` from nblm skill dir
