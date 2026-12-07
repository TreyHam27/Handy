#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "ERROR: $1" >&2
  exit 1
}

# 1. Frontend must never check or request macOS Accessibility permissions.
if grep -rnE "checkAccessibilityPermission|requestAccessibilityPermission" src/; then
  fail "Found macOS Accessibility permission check/request in src/"
fi

# 2. Backend must skip Enigo initialization on macOS.
grep -q "Skipping Enigo initialization on macOS" src-tauri/src/commands/mod.rs \
  || fail "Enigo macOS skip guard missing in src-tauri/src/commands/mod.rs"

# 3. Backend must keep copy-only / Carbon-shortcut / no-auto-update defaults on macOS.
grep -q "ClipboardHandling::CopyToClipboard" src-tauri/src/settings.rs \
  || fail "ClipboardHandling::CopyToClipboard default missing in src-tauri/src/settings.rs"
grep -q "PasteMethod::None" src-tauri/src/settings.rs \
  || fail "PasteMethod::None default missing in src-tauri/src/settings.rs"
grep -q "KeyboardImplementation::Tauri" src-tauri/src/settings.rs \
  || fail "KeyboardImplementation::Tauri default missing in src-tauri/src/settings.rs"

# 4. Backend must keep non-admin macOS copy-only fallback in clipboard.rs.
grep -q "Non-admin macOS build: copying transcription to clipboard" src-tauri/src/clipboard.rs \
  || fail "Non-admin macOS copy-only guard missing in src-tauri/src/clipboard.rs"

# 5. Backend must keep HandyKeys migration/block on macOS in shortcut/mod.rs.
grep -q "Non-admin macOS build: migrating keyboard_implementation from HandyKeys to Tauri" src-tauri/src/shortcut/mod.rs \
  || fail "Non-admin macOS HandyKeys migration guard missing in src-tauri/src/shortcut/mod.rs"

echo "OK: All non-admin macOS invariants verified."
