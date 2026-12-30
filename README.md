# Roll.Camera.Action Beacon

Remote, modular extraction rules for **Roll.Camera.Action**.

Each streaming source lives in its own isolated JSON file under `sources/` so updating one site's selectors, mirror domains, or manifest patterns never affects any other source.

## Layout

- `index.json` — Central router manifest listing every source, its `version`, `sha256`, `enabled` flag, `priority`, and `minAppVersion`.
- `sources/<id>.json` — Data-only extraction rules for one individual source (no executable code, no API keys, no secrets).

## How to Update a Source

1. Edit only the relevant file, e.g. `sources/vidsrc.json`.
2. Bump its `version` (e.g., `"1.0.0"` → `"1.0.1"`).
3. Recompute its SHA-256 hash and update the matching entry in `index.json`:
   ```powershell
   (Get-FileHash .\sources\vidsrc.json -Algorithm SHA256).Hash.ToLower()
   ```
4. Bump `updatedAt` in `index.json` and commit/push to `main`.

Installed apps check `index.json` every **1 hour** in the background (using `ETag` / `If-None-Match`) and download **only** the individual source file(s) whose `version` or `sha256` changed. If any download or hash check fails, apps keep their last-known-good cached copy.
