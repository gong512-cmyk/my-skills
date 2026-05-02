#!/usr/bin/env python3
"""
Refresh nblm Google auth by extracting cookies from Chrome (macOS).

Requirements:
  pip install pycookiecheat --break-system-packages

Usage:
  python3 refresh_nblm_auth.py [--check]

Options:
  --check   Verify existing auth age without refreshing.
"""

import argparse
import json
import sys
from datetime import datetime, timezone, timedelta
from pathlib import Path

NBLM_AUTH_FILE = Path.home() / ".openclaw/workspace/skills/nblm/data/auth/google.json"
CHROME_REFRESH_URL = "https://notebooklm.google.com"


def extract_chrome_cookies() -> dict:
    try:
        import pycookiecheat
    except ImportError:
        sys.exit(
            "❌ pycookiecheat not installed.\n"
            "   Run: /opt/homebrew/bin/python3.13 -m pip install pycookiecheat --break-system-packages"
        )
    return pycookiecheat.chrome_cookies(CHROME_REFRESH_URL, browser="Chrome")


def build_storage_state(cookies: dict) -> dict:
    playwright_cookies = [
        {
            "name": k,
            "value": v,
            "domain": ".google.com",
            "path": "/",
            "expires": -1,
            "httpOnly": False,
            "secure": k.startswith("__Secure-") or k in ("SAPISID", "APISID", "HSID", "SSID"),
            "sameSite": "Lax",
        }
        for k, v in cookies.items()
    ]
    return {
        "cookies": playwright_cookies,
        "origins": [],
        "notebooklm_updated_at": datetime.now(timezone.utc).isoformat(),
    }


def get_auth_age(auth_file: Path) -> tuple[bool, float | None]:
    """Returns (exists, age_hours). age_hours=None if timestamp not found."""
    if not auth_file.exists():
        return False, None
    try:
        data = json.loads(auth_file.read_text())
        ts = data.get("notebooklm_updated_at")
        if ts:
            updated = datetime.fromisoformat(ts)
            age_hours = (datetime.now(timezone.utc) - updated).total_seconds() / 3600
            return True, age_hours
    except Exception:
        pass
    return True, None


def check_mode():
    exists, age = get_auth_age(NBLM_AUTH_FILE)
    if not exists:
        print("⚠️  Auth file not found. Run without --check to create it.")
        return
    if age is None:
        print("⚠️  Auth file exists but age unknown (no timestamp).")
        return
    status = "✅ Fresh" if age < 24 else ("⚠️  Stale (>24h)" if age < 240 else "❌ Expired (>10d)")
    print(f"{status} — auth age: {age:.1f}h ({NBLM_AUTH_FILE})")


def refresh():
    print("🔑 Extracting Google cookies from Chrome…")
    cookies = extract_chrome_cookies()
    if not cookies:
        sys.exit("❌ No cookies found. Make sure Chrome is open and you're logged in to Google.")

    state = build_storage_state(cookies)
    NBLM_AUTH_FILE.parent.mkdir(parents=True, exist_ok=True)
    NBLM_AUTH_FILE.write_text(json.dumps(state, indent=2))
    print(f"✅ Done: {len(cookies)} cookies written → {NBLM_AUTH_FILE}")


def main():
    parser = argparse.ArgumentParser(description="Refresh nblm Google auth from Chrome cookies")
    parser.add_argument("--check", action="store_true", help="Check auth age without refreshing")
    args = parser.parse_args()

    if args.check:
        check_mode()
    else:
        refresh()


if __name__ == "__main__":
    main()
