# Handy (Non-Admin macOS Fork)

This fork of [cjpais/Handy](https://github.com/cjpais/Handy) is modified to run on macOS **without administrator privileges** and **without macOS Accessibility or Input Monitoring permissions**.

## What Changed vs. Upstream

1. **Copy-only output on macOS (no synthetic `Cmd+V` keystrokes):**
   - `PasteMethod` defaults to `none` and `ClipboardHandling` defaults to `copy_to_clipboard`.
   - `Enigo` initialization (`initialize_enigo`) is skipped on macOS so macOS never prompts for Accessibility permissions.
   - Any paste method that would normally simulate keystrokes (`ctrl_v`, `direct`, etc.) and `auto_submit` are disabled on macOS and fall back to copying the transcription to the clipboard. Press `Cmd+V` manually to paste.
2. **Standard Carbon global shortcuts (no `CGEventTap` / `handy-keys`):**
   - `KeyboardImplementation` defaults to `tauri` (`tauri-plugin-global-shortcut`, backed by macOS Carbon `RegisterEventHotKey`), which works without Accessibility or Input Monitoring permissions.
   - Existing configs using `handy_keys` are automatically migrated to `tauri` on launch, and switching to `handy_keys` is disabled on macOS.
   - Default shortcuts (`Option+Space` to transcribe, `Escape` to cancel) work out of the box, or you can bind any standard multi-key shortcut (such as `Cmd+Shift+Space`).
3. **Microphone-only onboarding:**
   - Startup and onboarding only check/request **Microphone** access (which standard non-admin macOS accounts can approve). The Accessibility permission gate is removed.
4. **Upstream auto-updates disabled by default:**
   - Automatic update checks default to `false` on macOS so upstream releases do not overwrite this fork.

## Installing Without Admin Access

1. Download the macOS build artifact from the **macOS Non-Admin Build** GitHub Actions workflow (or build locally below).
2. Copy `Handy.app` into your user-level Applications folder:
   ```bash
   mkdir -p ~/Applications
   cp -R Handy.app ~/Applications/
   ```
3. Clear the macOS quarantine attribute (no `sudo` required):
   ```bash
   xattr -dr com.apple.quarantine ~/Applications/Handy.app
   ```
4. Launch `~/Applications/Handy.app` and grant **Microphone** access when prompted.

## Building Locally on macOS

Requires Rust (`cargo`), [Bun](https://bun.sh) (or Node/npm), and Xcode Command Line Tools:

```bash
bun install
bun run tauri build
mkdir -p ~/Applications
cp -R src-tauri/target/release/bundle/macos/Handy.app ~/Applications/
```

## Automatic Upstream Sync

The [Sync Upstream](.github/workflows/sync-upstream.yml) workflow runs daily at 06:00 UTC (and can be triggered manually via **Actions → Sync Upstream → Run workflow**):

- Merges new commits from `cjpais/Handy` `main` while keeping this fork's `.github/workflows/`.
- Runs `scripts/verify-non-admin-macos.sh` and `bun run build` before committing to ensure no Accessibility permission prompts or synthetic-paste regressions were introduced.
- Automatically builds fresh unsigned macOS `.app` artifacts whenever new upstream commits are merged.
- If a merge conflict or guardrail check fails, it aborts cleanly and opens a GitHub Issue with the exact conflicting files and resolution steps.
